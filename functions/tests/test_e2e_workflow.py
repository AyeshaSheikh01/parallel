"""End-to-end simulation of a complete Parallel decision workflow."""

from __future__ import annotations

from app.agents.consequence_agent import ConsequenceAgent
from app.agents.decision_agent import DecisionAgent
from app.agents.understanding_agent import UnderstandingAgent
from app.models.agent_schemas import (
    ConfidenceLevel,
    ConsequenceReport,
    DecisionProfile,
    DecisionVerdictReport,
    ReadinessStatus,
    VerdictCategory,
)
from app.orchestrator.decision_orchestrator import DecisionOrchestrator
from tests.conftest import (
    InMemoryDecisionStore,
    MockStructuredLLMClient,
    make_sample_consequence,
    make_sample_profile,
    make_sample_verdict,
)


def test_end_to_end_initial_followup_and_final_report() -> None:
    stage = {"turn": 1}

    def responder(schema, _sys, _user):
        if schema is DecisionProfile:
            if stage["turn"] == 1:
                return make_sample_profile(
                    readiness=ReadinessStatus.MORE_INFORMATION_HELPFUL,
                    constraints=["Family funding unconfirmed"],
                    missing=["Family financial support"],
                    questions=["Is your family financially supporting the move?"],
                )
            return make_sample_profile(
                readiness=ReadinessStatus.ENOUGH_INFORMATION,
                constraints=["Family covers 70% of rent; part-time tutoring covers rest"],
                missing=[],
                questions=[],
            )
        if schema is ConsequenceReport:
            conf = ConfidenceLevel.MODERATE if stage["turn"] == 1 else ConfidenceLevel.HIGH
            return make_sample_consequence(confidence=conf)
        if schema is DecisionVerdictReport:
            if stage["turn"] == 1:
                return make_sample_verdict(
                    verdict=VerdictCategory.BALANCED,
                    confidence=ConfidenceLevel.MODERATE,
                )
            if stage["turn"] == 2:
                return make_sample_verdict(
                    verdict=VerdictCategory.FAVOURABLE_WITH_CONDITIONS,
                    confidence=ConfidenceLevel.HIGH,
                    changed=True,
                    change_explanation="Confirmed family support removes the primary financial blocker.",
                )
            return make_sample_verdict(
                verdict=VerdictCategory.FAVOURABLE_WITH_CONDITIONS,
                confidence=ConfidenceLevel.HIGH,
            )
        raise AssertionError(f"Unexpected schema {schema}")

    store = InMemoryDecisionStore()
    llm = MockStructuredLLMClient(responder)
    orch = DecisionOrchestrator(
        store=store,
        understanding_agent=UnderstandingAgent(llm),
        consequence_agent=ConsequenceAgent(llm),
        decision_agent=DecisionAgent(llm),
    )

    # 1. User submits a decision -> Stage 1 Initial Assessment
    step1 = orch.start_decision(
        uid="uid_ayesha",
        email="ayesha@example.com",
        display_name="Ayesha",
        decision_text="I'm thinking about moving to Islamabad for university, but I'm not sure if it's the right decision.",
        decision_id="dec_e2e_isb",
        request_id="req_1",
    )
    assert step1.stage == "exploringPossibilities"
    assert step1.current_verdict == VerdictCategory.BALANCED.value
    assert step1.report_version == 1
    assert "Is your family financially supporting the move?" in step1.assistant_message

    # 2. User answers the clarification question -> Stage 2 Updated Verdict
    stage["turn"] = 2
    step2 = orch.process_followup(
        uid="uid_ayesha",
        decision_id="dec_e2e_isb",
        message_text="Yes, my family will cover 70% of hostel costs and I can tutor part-time.",
        request_id="req_2",
    )
    assert step2.stage == "comparingFutures"
    assert step2.current_verdict == VerdictCategory.FAVOURABLE_WITH_CONDITIONS.value
    assert step2.report_version == 2
    assert "Confirmed family support" in step2.assistant_message

    # 3. User requests Final Report -> Stage 3 Final Report (historical reports preserved!)
    stage["turn"] = 3
    step3 = orch.generate_final_report(
        uid="uid_ayesha",
        decision_id="dec_e2e_isb",
        request_id="req_3",
    )
    assert step3.status == "completed"
    assert step3.stage == "finalReport"
    assert step3.report_version == 3
    assert step3.report is not None
    assert step3.report.verdict == VerdictCategory.FAVOURABLE_WITH_CONDITIONS.value

    # Verify versioned history was NOT overwritten
    assert len(store.reports["dec_e2e_isb"]) == 3
    assert [r["report_id"] for r in store.reports["dec_e2e_isb"]] == [
        "report_v1",
        "report_v2",
        "report_v3",
    ]
    # Verify structured execution logs exist for all stages
    assert len(store.execution_logs["dec_e2e_isb"]) >= 8
