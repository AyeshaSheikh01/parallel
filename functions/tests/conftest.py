"""Shared test fixtures, mocked Gemini client, and in-memory DecisionStore."""

from __future__ import annotations

import copy
from dataclasses import dataclass
from typing import Any, Callable, Dict, List, Optional, Type, TypeVar

from pydantic import BaseModel

from app.models.agent_schemas import (
    AlternativeAnalysis,
    ConfidenceLevel,
    ConsequenceReport,
    DecisionCategoryEnum,
    DecisionProfile,
    DecisionVerdictReport,
    DimensionAnalysis,
    FinalReportDocument,
    ReadinessStatus,
    VerdictCategory,
)
from app.models.api_schemas import OrchestratorResponseDTO
from app.models.execution_log import ExecutionLog, TokenUsage
from app.repositories.firestore_repository import StoredDecisionRecord
from app.services.gemini_service import GeminiResult

TModel = TypeVar("TModel", bound=BaseModel)


class MockStructuredLLMClient:
    """Deterministic test double recording calls without hitting Gemini API."""

    def __init__(
        self,
        responder: Callable[[Type[BaseModel], str, str], BaseModel],
        model_name: str = "gemini-3.8-flash",
    ) -> None:
        self._responder = responder
        self.model_name = model_name
        self.calls: List[Dict[str, Any]] = []

    def generate_structured(
        self,
        *,
        system_instruction: str,
        user_prompt: str,
        response_schema: Type[TModel],
        temperature: float = 0.2,
    ) -> GeminiResult[TModel]:
        self.calls.append(
            {
                "schema": response_schema.__name__,
                "system_instruction": system_instruction,
                "user_prompt": user_prompt,
                "temperature": temperature,
            }
        )
        result = self._responder(response_schema, system_instruction, user_prompt)
        return GeminiResult(
            data=result,  # type: ignore[arg-type]
            model_identifier=self.model_name,
            token_usage=TokenUsage(
                prompt_tokens=220,
                candidates_tokens=180,
                total_tokens=400,
            ),
        )


@dataclass
class InMemoryDecisionStore:
    """In-memory implementation of DecisionStore for unit and E2E tests."""

    users: Dict[str, Dict[str, Any]]
    decisions: Dict[str, StoredDecisionRecord]
    messages: Dict[str, List[Dict[str, Any]]]
    reports: Dict[str, List[Dict[str, Any]]]
    execution_logs: Dict[str, List[ExecutionLog]]
    idempotency: Dict[str, OrchestratorResponseDTO]

    def __init__(self) -> None:
        self.users = {}
        self.decisions = {}
        self.messages = {}
        self.reports = {}
        self.execution_logs = {}
        self.idempotency = {}

    def ensure_user_doc(
        self, uid: str, email: Optional[str], display_name: Optional[str]
    ) -> None:
        if uid not in self.users:
            self.users[uid] = {
                "uid": uid,
                "email": email or "",
                "display_name": display_name or "",
            }

    def get_decision(self, uid: str, decision_id: str) -> Optional[StoredDecisionRecord]:
        # Intentionally look up by decision_id first so tests can assert ownership checks!
        rec = self.decisions.get(decision_id)
        if rec is None:
            return None
        return copy.deepcopy(rec)

    def get_idempotent_response(
        self, uid: str, decision_id: str, request_id: str
    ) -> Optional[OrchestratorResponseDTO]:
        key = f"{uid}:{decision_id}:{request_id}"
        cached = self.idempotency.get(key)
        if cached is None:
            return None
        return cached.model_copy(update={"idempotent_replay": True})

    def create_or_init_decision(
        self,
        *,
        uid: str,
        decision_id: str,
        title: str,
        original_input: str,
        decision_category: str,
    ) -> StoredDecisionRecord:
        rec = StoredDecisionRecord(
            decision_id=decision_id,
            owner_uid=uid,
            title=title,
            original_input=original_input,
            decision_category=decision_category,
            status="inProgress",
            stage="understanding",
        )
        self.decisions[decision_id] = rec
        self.messages.setdefault(decision_id, [])
        self.reports.setdefault(decision_id, [])
        self.execution_logs.setdefault(decision_id, [])
        return copy.deepcopy(rec)

    def append_message(
        self,
        *,
        uid: str,
        decision_id: str,
        message_id: str,
        sender: str,
        text: str,
        message_type: str,
        suggested_responses: Optional[List[str]] = None,
    ) -> None:
        self.messages.setdefault(decision_id, []).append(
            {
                "id": message_id,
                "sender": sender,
                "text": text,
                "message_type": message_type,
                "suggested_responses": suggested_responses or [],
            }
        )
        if sender == "user" and decision_id in self.decisions:
            self.decisions[decision_id].user_messages.append(text)

    def save_execution_logs(
        self, *, uid: str, decision_id: str, logs: List[ExecutionLog]
    ) -> None:
        self.execution_logs.setdefault(decision_id, []).extend(logs)

    def save_analysis_snapshot(
        self,
        *,
        uid: str,
        decision_id: str,
        title: str,
        decision_category: str,
        status: str,
        stage: str,
        decision_profile: Optional[DecisionProfile],
        consequence_report: Optional[ConsequenceReport],
        verdict_report: Optional[DecisionVerdictReport],
        response_dto: OrchestratorResponseDTO,
        request_id: Optional[str],
    ) -> tuple[Optional[str], int]:
        rec = self.decisions[decision_id]
        rec.title = title
        rec.decision_category = decision_category
        rec.status = status
        rec.stage = stage
        if decision_profile is not None:
            rec.decision_profile = decision_profile
        if consequence_report is not None:
            rec.consequence_report = consequence_report
        if verdict_report is not None:
            rec.latest_verdict = verdict_report

        report_id: Optional[str] = None
        if verdict_report is not None or consequence_report is not None:
            rec.report_version += 1
            report_id = f"report_v{rec.report_version}"
            rec.current_report_id = report_id
            self.reports.setdefault(decision_id, []).append(
                {
                    "report_id": report_id,
                    "version": rec.report_version,
                    "stage": stage,
                    "decision_profile": decision_profile,
                    "consequence_report": consequence_report,
                    "decision_verdict": verdict_report,
                }
            )

        if request_id:
            key = f"{uid}:{decision_id}:{request_id}"
            self.idempotency[key] = response_dto.model_copy(
                update={"report_id": report_id, "report_version": rec.report_version or None}
            )

        return report_id, rec.report_version

    def delete_decision(self, uid: str, decision_id: str) -> None:
        self.decisions.pop(decision_id, None)
        self.messages.pop(decision_id, None)
        self.reports.pop(decision_id, None)
        self.execution_logs.pop(decision_id, None)
        prefix = f"{uid}:{decision_id}:"
        for key in [k for k in self.idempotency if k.startswith(prefix)]:
            del self.idempotency[key]


def make_sample_profile(
    *,
    summary: str = "Moving to Islamabad for university",
    category: DecisionCategoryEnum = DecisionCategoryEnum.EDUCATION,
    readiness: ReadinessStatus = ReadinessStatus.MORE_INFORMATION_HELPFUL,
    constraints: Optional[List[str]] = None,
    circumstances: Optional[List[str]] = None,
    priorities: Optional[List[str]] = None,
    alternatives: Optional[List[str]] = None,
    missing: Optional[List[str]] = None,
    questions: Optional[List[str]] = None,
) -> DecisionProfile:
    return DecisionProfile(
        decision_summary=summary,
        decision_category=category,
        reasons=["Stronger academic program", "Personal independence"],
        goals=["Complete undergraduate degree with solid career options"],
        priorities=priorities if priorities is not None else ["Academic quality", "Financial sustainability"],
        circumstances=circumstances if circumstances is not None else ["Considering relocating from home city"],
        constraints=constraints if constraints is not None else ["Monthly living budget uncertain"],
        alternatives=alternatives
        if alternatives is not None
        else ["Move to Islamabad", "Stay in current city", "Defer one year or transfer later"],
        missing_information=missing
        if missing is not None
        else ["Family financial support", "Admission confirmation"],
        clarification_questions=questions
        if questions is not None
        else ["Have you already secured admission?", "Is your family financially supporting the move?"],
        readiness_status=readiness,
    )


def make_sample_consequence(
    *, confidence: ConfidenceLevel = ConfidenceLevel.MODERATE
) -> ConsequenceReport:
    return ConsequenceReport(
        consequence_summary="Relocating offers academic and independence upside but adds housing cost and distance from family.",
        benefits=["Access to target university ecosystem", "Independent life skills"],
        challenges=["Higher recurring living expenses", "Initial adaptation period"],
        risks=["Living expenses exceeding budget if unverified"],
        opportunities=["Campus networking and internships in Islamabad"],
        dimension_analysis=[
            DimensionAnalysis(
                dimension="Financial",
                benefits=["Potential scholarship eligibility"],
                challenges=["Hostel, food, and travel costs"],
                risks=["Budget shortfall in semester 1"],
                uncertainties=["Exact monthly rent and family support level"],
                conditions_that_improve_outcome=["Written 12-month family or scholarship budget"],
                conditions_that_worsen_outcome=["Uncapped debt or no emergency reserve"],
            )
        ],
        alternatives_analysis=[
            AlternativeAnalysis(
                code="Path A",
                title="Move to Islamabad",
                subtitle="Relocate for full university experience",
                description="Commit to Islamabad university living independently.",
                advantages=["Stronger campus network", "Autonomy"],
                disadvantages=["Higher living expenses", "Distance from family"],
                risks=["Unbudgeted living costs"],
                short_term_effects="Transition to hostel or flat in first 90 days.",
                long_term_effects="Broader professional network upon graduation.",
                financial_considerations="Requires verified monthly housing and food budget.",
                career_or_academic_implications="Direct access to Islamabad internships.",
                personal_and_family_considerations="Fewer spontaneous family visits.",
                branch_milestones=["Confirm admission", "Secure housing", "Complete year 1"],
            ),
            AlternativeAnalysis(
                code="Path B",
                title="Stay in current city",
                subtitle="Preserve stability and lower costs",
                description="Study locally while minimizing housing overhead.",
                advantages=["Lower living cost", "Family support nearby"],
                disadvantages=["Less independence pressure"],
                risks=["Narrower external network unless proactive"],
                short_term_effects="Low-friction transition.",
                long_term_effects="Stronger savings after graduation.",
                financial_considerations="Minimal relocation cost.",
                career_or_academic_implications="Depends on local university and remote internships.",
                personal_and_family_considerations="High family proximity.",
                branch_milestones=["Enroll locally", "Save living costs", "Seek internships"],
            ),
        ],
        important_uncertainties=["Exact family monthly contribution", "Admission status"],
        assumptions=["Admission offer is still pending or conditional"],
        critical_missing_information=[],
        preliminary_assessment="Promising if housing and tuition are sustainably funded.",
        assessment_confidence=confidence,
    )


def make_sample_verdict(
    *,
    verdict: VerdictCategory = VerdictCategory.FAVOURABLE_WITH_CONDITIONS,
    confidence: ConfidenceLevel = ConfidenceLevel.MODERATE,
    changed: Optional[bool] = None,
    change_explanation: Optional[str] = None,
) -> DecisionVerdictReport:
    return DecisionVerdictReport(
        verdict=verdict,
        verdict_summary="Moving to Islamabad aligns well with academic goals provided living costs are sustainably covered.",
        reasoning="Your priorities favor academic growth and independence, while financial strain is the main constraint.",
        strongest_supporting_factors=["Target university alignment", "Independence growth"],
        strongest_counterarguments=["Unverified housing costs could create ongoing stress"],
        key_tradeoffs=["Higher living expense vs stronger academic/career network"],
        conditions=["Confirm admission offer", "Verify 6–12 month living budget"],
        what_could_change_the_verdict=["Insufficient family support would shift toward staying locally"],
        recommended_next_steps=["Calculate 12-month Islamabad living budget", "Confirm admission timeline"],
        confidence_level=confidence,
        verdict_changed_from_previous=changed,
        change_explanation=change_explanation,
        final_report=FinalReportDocument(
            decision_summary="Evaluating whether to relocate to Islamabad for university.",
            final_verdict=verdict,
            main_reasoning="Strong alignment with growth priorities if budget conditions hold.",
            advantages=["Stronger university opportunities", "Personal independence"],
            disadvantages=["Higher monthly living costs", "Distance from family"],
            major_risks=["Underestimating semester 1 living costs"],
            important_tradeoffs=["Autonomy and network vs financial predictability"],
            remaining_uncertainties=["Exact hostel/flat rent"],
            recommended_next_steps=["Finalize 12-month budget", "Confirm admission & housing deadlines"],
            best_fit_path_title="Path A — Move to Islamabad (with verified budget)",
            comparison_summary="Path A maximizes growth if funded; Path B protects budget and family proximity.",
        ),
    )
