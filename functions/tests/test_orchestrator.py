"""Unit tests for the deterministic Python Orchestrator."""

from __future__ import annotations

import pytest

from app.agents.consequence_agent import ConsequenceAgent
from app.agents.decision_agent import DecisionAgent
from app.agents.understanding_agent import UnderstandingAgent
from app.models.agent_schemas import (
    ConsequenceReport,
    DecisionProfile,
    DecisionVerdictReport,
    ReadinessStatus,
    VerdictCategory,
)
from app.models.execution_log import ExecutionStatus
from app.orchestrator.decision_orchestrator import DecisionOrchestrator
from app.services.gemini_service import GeminiInvalidResponseError
from tests.conftest import (
    InMemoryDecisionStore,
    MockStructuredLLMClient,
    make_sample_consequence,
    make_sample_profile,
    make_sample_verdict,
)


def _build_orchestrator(responder) -> tuple[DecisionOrchestrator, InMemoryDecisionStore, MockStructuredLLMClient]:
    llm = MockStructuredLLMClient(responder)
    store = InMemoryDecisionStore()
    orch = DecisionOrchestrator(
        store=store,
        understanding_agent=UnderstandingAgent(llm),
        consequence_agent=ConsequenceAgent(llm),
        decision_agent=DecisionAgent(llm),
    )
    return orch, store, llm


def test_initial_execution_order_and_idempotency() -> None:
    def responder(schema, _sys, _user):
        if schema is DecisionProfile:
            return make_sample_profile(readiness=ReadinessStatus.MORE_INFORMATION_HELPFUL)
        if schema is ConsequenceReport:
            return make_sample_consequence()
        if schema is DecisionVerdictReport:
            return make_sample_verdict()
        raise AssertionError(f"Unexpected schema {schema}")

    orch, store, llm = _build_orchestrator(responder)

    first = orch.start_decision(
        uid="user_1",
        email="u@example.com",
        display_name="User One",
        decision_text="Should I move to Islamabad for university?",
        decision_id="dec_100",
        request_id="req_abc",
    )

    assert first.agents_executed == [
        "understanding_agent",
        "consequence_agent",
        "decision_agent",
    ]
    assert first.current_verdict == VerdictCategory.FAVOURABLE_WITH_CONDITIONS.value
    assert first.report_version == 1
    assert len(first.scenarios) == 2
    assert not first.idempotent_replay

    # Duplicate submission with same request_id must NOT call Gemini again
    second = orch.start_decision(
        uid="user_1",
        email="u@example.com",
        display_name="User One",
        decision_text="Should I move to Islamabad for university?",
        decision_id="dec_100",
        request_id="req_abc",
    )
    assert second.idempotent_replay is True
    assert len(llm.calls) == 3
    assert len(store.reports["dec_100"]) == 1


def test_critical_missing_info_blocks_downstream_agents() -> None:
    def responder(schema, _sys, _user):
        if schema is DecisionProfile:
            return make_sample_profile(
                readiness=ReadinessStatus.CRITICAL_INFORMATION_MISSING,
                questions=["What exact decision are you choosing between?"],
            )
        raise AssertionError("Consequence/Decision agents should not be called!")

    orch, store, llm = _build_orchestrator(responder)
    res = orch.start_decision(
        uid="user_1",
        email=None,
        display_name=None,
        decision_text="Not sure what to do.",
        decision_id="dec_missing",
    )

    assert res.stage == "contextGathering"
    assert res.agents_executed == ["understanding_agent"]
    assert res.clarification_questions == ["What exact decision are you choosing between?"]
    assert len(llm.calls) == 1
    statuses = [log.status for log in store.execution_logs["dec_missing"]]
    assert statuses == [
        ExecutionStatus.SUCCEEDED,
        ExecutionStatus.SKIPPED,
        ExecutionStatus.SKIPPED,
    ]


def test_selective_rerun_skips_consequence_agent_when_facts_unchanged() -> None:
    turn = {"step": 0}

    def responder(schema, _sys, _user):
        if schema is DecisionProfile:
            if turn["step"] == 0:
                return make_sample_profile(
                    priorities=["Academic quality"],
                    constraints=["Budget cap"],
                    circumstances=["Living at home"],
                )
            # Follow-up only shifts priorities, no new constraints/circumstances/alternatives
            return make_sample_profile(
                priorities=["Personal independence", "Academic quality"],
                constraints=["Budget cap"],
                circumstances=["Living at home"],
            )
        if schema is ConsequenceReport:
            return make_sample_consequence()
        if schema is DecisionVerdictReport:
            return make_sample_verdict(
                changed=(turn["step"] > 0),
                change_explanation="Updated priority weighting." if turn["step"] > 0 else None,
            )
        raise AssertionError("Unexpected schema")

    orch, store, llm = _build_orchestrator(responder)
    orch.start_decision(
        uid="user_1",
        email=None,
        display_name=None,
        decision_text="Should I move to Islamabad for university?",
        decision_id="dec_selective",
    )
    assert len(llm.calls) == 3

    turn["step"] = 1
    followup = orch.process_followup(
        uid="user_1",
        decision_id="dec_selective",
        message_text="Actually, personal independence matters most to me.",
    )

    # Understanding + Decision ran; Consequence was SKIPPED!
    assert followup.agents_executed == ["understanding_agent", "decision_agent"]
    assert len(llm.calls) == 5
    assert followup.report_version == 2
    assert len(store.reports["dec_selective"]) == 2


def test_selective_rerun_runs_consequence_agent_when_constraints_change() -> None:
    turn = {"step": 0}

    def responder(schema, _sys, _user):
        if schema is DecisionProfile:
            if turn["step"] == 0:
                return make_sample_profile(constraints=["Monthly budget uncertain"])
            return make_sample_profile(
                constraints=["Full scholarship confirmed", "No family funding needed"],
                missing=[],
            )
        if schema is ConsequenceReport:
            return make_sample_consequence()
        if schema is DecisionVerdictReport:
            return make_sample_verdict(verdict=VerdictCategory.STRONGLY_FAVOURABLE)
        raise AssertionError("Unexpected schema")

    orch, _, llm = _build_orchestrator(responder)
    orch.start_decision(
        uid="user_1",
        email=None,
        display_name=None,
        decision_text="Should I move to Islamabad for university?",
        decision_id="dec_rerun_all",
    )
    turn["step"] = 1
    followup = orch.process_followup(
        uid="user_1",
        decision_id="dec_rerun_all",
        message_text="Good news: I received a full tuition and hostel scholarship!",
    )

    assert followup.agents_executed == [
        "understanding_agent",
        "consequence_agent",
        "decision_agent",
    ]
    assert len(llm.calls) == 6
    assert followup.current_verdict == VerdictCategory.STRONGLY_FAVOURABLE.value


def test_agent_failure_logs_failed_execution_and_propagates() -> None:
    def failing_responder(schema, _sys, _user):
        raise GeminiInvalidResponseError("Bad JSON")

    orch, store, _ = _build_orchestrator(failing_responder)
    with pytest.raises(GeminiInvalidResponseError):
        orch.start_decision(
            uid="user_1",
            email=None,
            display_name=None,
            decision_text="Should I switch jobs?",
            decision_id="dec_fail",
        )

    logs = store.execution_logs["dec_fail"]
    assert len(logs) == 1
    assert logs[0].status == ExecutionStatus.FAILED
    assert "GeminiInvalidResponseError" in (logs[0].error_information or "")
