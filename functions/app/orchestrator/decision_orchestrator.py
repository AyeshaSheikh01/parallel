"""Deterministic Python Orchestrator coordinating the three Parallel agents."""

from __future__ import annotations

import logging
import re
import uuid
from datetime import datetime, timezone
from typing import List, Optional

from app.agents.consequence_agent import ConsequenceAgent
from app.agents.decision_agent import DecisionAgent
from app.agents.understanding_agent import UnderstandingAgent
from app.models.agent_schemas import (
    ConsequenceInput,
    ConsequenceReport,
    DecisionAgentInput,
    DecisionProfile,
    DecisionVerdictReport,
    ReadinessStatus,
    UnderstandingInput,
)
from app.models.api_schemas import OrchestratorResponseDTO
from app.models.execution_log import ExecutionLog, ExecutionStatus
from app.orchestrator.mappers import (
    format_clarification_message,
    format_progressive_verdict_message,
    map_alternatives_to_scenarios,
    map_verdict_to_report_dto,
)
from app.repositories.firestore_repository import DecisionStore, StoredDecisionRecord
from app.services.auth_service import assert_decision_ownership

logger = logging.getLogger("parallel.orchestrator")

_FINAL_REPORT_INTENT_PATTERNS = (
    r"\bfinal\s+(decision\s+)?report\b",
    r"\bgenerate\s+final\b",
    r"\bready\s+for\s+(the\s+)?final\b",
    r"\bi('m|\s+am)\s+done\b",
    r"\bwrap\s+up\b",
)


def _derive_title(text: str) -> str:
    clean = " ".join(text.strip().split())
    if len(clean) <= 56:
        return clean
    return f"{clean[:53].rstrip()}..."


def _is_final_report_intent(message: str) -> bool:
    lower = message.lower().strip()
    return any(re.search(pattern, lower) for pattern in _FINAL_REPORT_INTENT_PATTERNS)


def _consequence_inputs_changed(
    previous: Optional[DecisionProfile], updated: DecisionProfile
) -> bool:
    """Determine if new facts/constraints/alternatives require re-running Agent 2."""
    if previous is None:
        return True
    if previous.decision_category != updated.decision_category:
        return True
    if previous.decision_summary.strip().lower() != updated.decision_summary.strip().lower():
        return True
    if set(previous.constraints) != set(updated.constraints):
        return True
    if set(previous.circumstances) != set(updated.circumstances):
        return True
    if set(previous.alternatives) != set(updated.alternatives):
        return True
    # If critical/material missing info was resolved, re-evaluate consequences.
    if len(updated.missing_information) < len(previous.missing_information):
        return True
    return False


def _skipped_log(decision_id: str, agent_name: str, reason: str, model_name: str) -> ExecutionLog:
    now = datetime.now(timezone.utc)
    return ExecutionLog(
        decision_id=decision_id,
        agent_name=agent_name,
        execution_id=f"exec_{uuid.uuid4().hex[:12]}",
        start_time=now,
        completion_time=now,
        status=ExecutionStatus.SKIPPED,
        input_summary=reason,
        output_summary="Skipped to avoid redundant Gemini call.",
        model_identifier=model_name,
        prompt_version="skipped",
    )


class DecisionOrchestrator:
    """Coordinates Understanding, Consequence, and Decision agents predictably."""

    def __init__(
        self,
        *,
        store: DecisionStore,
        understanding_agent: UnderstandingAgent,
        consequence_agent: ConsequenceAgent,
        decision_agent: DecisionAgent,
        model_name: str = "gemini-3.8-flash",
    ) -> None:
        self._store = store
        self._understanding = understanding_agent
        self._consequence = consequence_agent
        self._decision = decision_agent
        self._model_name = model_name

    def start_decision(
        self,
        *,
        uid: str,
        email: Optional[str],
        display_name: Optional[str],
        decision_text: str,
        decision_id: Optional[str] = None,
        request_id: Optional[str] = None,
        deep_mode: bool = True,
    ) -> OrchestratorResponseDTO:
        clean_text = decision_text.strip()
        resolved_id = (decision_id or "").strip() or f"dec_{uuid.uuid4().hex[:12]}"

        self._store.ensure_user_doc(uid, email, display_name)

        if request_id:
            cached = self._store.get_idempotent_response(uid, resolved_id, request_id)
            if cached is not None:
                return cached

        existing = self._store.get_decision(uid, resolved_id)
        if existing is not None:
            assert_decision_ownership(uid, existing.owner_uid)
        else:
            self._store.create_or_init_decision(
                uid=uid,
                decision_id=resolved_id,
                title=_derive_title(clean_text),
                original_input=clean_text,
                decision_category="personal",
            )

        self._store.append_message(
            uid=uid,
            decision_id=resolved_id,
            message_id=f"msg_{uuid.uuid4().hex[:12]}_u",
            sender="user",
            text=clean_text,
            message_type="decision_prompt",
        )

        logs: List[ExecutionLog] = []
        agents_executed: List[str] = []

        # Step 1: Understanding Agent
        try:
            u_res = self._understanding.run(
                decision_id=resolved_id,
                raw_input=UnderstandingInput(original_decision=clean_text),
            )
            logs.append(u_res.execution_log)
            agents_executed.append(self._understanding.agent_name)
        except Exception as exc:
            if hasattr(exc, "execution_log"):
                logs.append(exc.execution_log)
                self._store.save_execution_logs(uid=uid, decision_id=resolved_id, logs=logs)
            raise

        profile = u_res.output
        title = _derive_title(clean_text)

        # Step 2: Check readiness before invoking heavy downstream agents
        if profile.readiness_status == ReadinessStatus.CRITICAL_INFORMATION_MISSING:
            logs.append(
                _skipped_log(
                    resolved_id,
                    self._consequence.agent_name,
                    "Critical information missing in DecisionProfile",
                    self._model_name,
                )
            )
            logs.append(
                _skipped_log(
                    resolved_id,
                    self._decision.agent_name,
                    "Critical information missing in DecisionProfile",
                    self._model_name,
                )
            )
            assistant_msg = format_clarification_message(profile)
            suggestions = list(profile.clarification_questions[:3])
            dto = OrchestratorResponseDTO(
                decision_id=resolved_id,
                title=title,
                decision_category=profile.decision_category.value,
                status="inProgress",
                stage="contextGathering",
                assistant_message=assistant_msg,
                suggested_responses=suggestions,
                clarification_questions=list(profile.clarification_questions),
                agents_executed=agents_executed,
            )
            self._store.append_message(
                uid=uid,
                decision_id=resolved_id,
                message_id=f"msg_{uuid.uuid4().hex[:12]}_p",
                sender="parallel",
                text=assistant_msg,
                message_type="clarification",
                suggested_responses=suggestions,
            )
            self._store.save_execution_logs(uid=uid, decision_id=resolved_id, logs=logs)
            self._store.save_analysis_snapshot(
                uid=uid,
                decision_id=resolved_id,
                title=title,
                decision_category=profile.decision_category.value,
                status="inProgress",
                stage="contextGathering",
                decision_profile=profile,
                consequence_report=None,
                verdict_report=None,
                response_dto=dto,
                request_id=request_id,
            )
            return dto

        # Step 3 & 4: Consequence Agent -> Decision Agent (Stage 1 Preliminary Verdict)
        consequence, verdict = self._run_consequence_and_decision(
            uid=uid,
            decision_id=resolved_id,
            original_decision=clean_text,
            profile=profile,
            followups=[],
            existing_consequence=None,
            previous_verdict=None,
            force_consequence=True,
            is_final=False,
            deep_mode=deep_mode,
            logs=logs,
            agents_executed=agents_executed,
        )

        scenarios = map_alternatives_to_scenarios(consequence)
        report_dto = map_verdict_to_report_dto(verdict, scenarios)
        assistant_msg = format_progressive_verdict_message(
            profile=profile,
            consequence=consequence,
            verdict=verdict,
            is_followup=False,
            is_final=False,
        )
        suggestions = self._build_stage_suggestions(profile, is_final=False)

        dto = OrchestratorResponseDTO(
            decision_id=resolved_id,
            title=title,
            decision_category=profile.decision_category.value,
            status="inProgress",
            stage="exploringPossibilities",
            assistant_message=assistant_msg,
            suggested_responses=suggestions,
            clarification_questions=list(profile.clarification_questions),
            current_verdict=verdict.verdict.value,
            scenarios=scenarios,
            report=report_dto,
            agents_executed=agents_executed,
        )

        self._store.append_message(
            uid=uid,
            decision_id=resolved_id,
            message_id=f"msg_{uuid.uuid4().hex[:12]}_p",
            sender="parallel",
            text=assistant_msg,
            message_type="preliminary_verdict",
            suggested_responses=suggestions,
        )
        self._store.save_execution_logs(uid=uid, decision_id=resolved_id, logs=logs)
        report_id, report_version = self._store.save_analysis_snapshot(
            uid=uid,
            decision_id=resolved_id,
            title=title,
            decision_category=profile.decision_category.value,
            status="inProgress",
            stage="exploringPossibilities",
            decision_profile=profile,
            consequence_report=consequence,
            verdict_report=verdict,
            response_dto=dto,
            request_id=request_id,
        )
        return dto.model_copy(
            update={"report_id": report_id, "report_version": report_version or None}
        )

    def process_followup(
        self,
        *,
        uid: str,
        decision_id: str,
        message_text: str,
        request_id: Optional[str] = None,
        deep_mode: bool = True,
    ) -> OrchestratorResponseDTO:
        clean_msg = message_text.strip()
        if request_id:
            cached = self._store.get_idempotent_response(uid, decision_id, request_id)
            if cached is not None:
                return cached

        record = self._load_owned_decision(uid, decision_id)

        if _is_final_report_intent(clean_msg) and record.decision_profile is not None:
            return self.generate_final_report(
                uid=uid,
                decision_id=decision_id,
                request_id=request_id,
                user_trigger_message=clean_msg,
            )

        self._store.append_message(
            uid=uid,
            decision_id=decision_id,
            message_id=f"msg_{uuid.uuid4().hex[:12]}_u",
            sender="user",
            text=clean_msg,
            message_type="followup",
        )

        followups = [*record.user_messages, clean_msg]
        original_decision = record.original_input or (
            record.user_messages[0] if record.user_messages else clean_msg
        )

        logs: List[ExecutionLog] = []
        agents_executed: List[str] = []

        # Run Understanding Agent to incorporate new information into DecisionProfile
        try:
            u_res = self._understanding.run(
                decision_id=decision_id,
                raw_input=UnderstandingInput(
                    original_decision=original_decision,
                    follow_up_messages=followups[1:] if len(followups) > 1 else [clean_msg],
                    existing_profile=record.decision_profile,
                ),
            )
            logs.append(u_res.execution_log)
            agents_executed.append(self._understanding.agent_name)
        except Exception as exc:
            if hasattr(exc, "execution_log"):
                logs.append(exc.execution_log)
                self._store.save_execution_logs(uid=uid, decision_id=decision_id, logs=logs)
            raise

        updated_profile = u_res.output

        if updated_profile.readiness_status == ReadinessStatus.CRITICAL_INFORMATION_MISSING:
            logs.append(
                _skipped_log(
                    decision_id,
                    self._consequence.agent_name,
                    "Still missing critical information after follow-up",
                    self._model_name,
                )
            )
            logs.append(
                _skipped_log(
                    decision_id,
                    self._decision.agent_name,
                    "Still missing critical information after follow-up",
                    self._model_name,
                )
            )
            assistant_msg = format_clarification_message(updated_profile)
            suggestions = list(updated_profile.clarification_questions[:3])
            dto = OrchestratorResponseDTO(
                decision_id=decision_id,
                title=record.title,
                decision_category=updated_profile.decision_category.value,
                status="inProgress",
                stage="contextGathering",
                assistant_message=assistant_msg,
                suggested_responses=suggestions,
                clarification_questions=list(updated_profile.clarification_questions),
                agents_executed=agents_executed,
            )
            self._store.append_message(
                uid=uid,
                decision_id=decision_id,
                message_id=f"msg_{uuid.uuid4().hex[:12]}_p",
                sender="parallel",
                text=assistant_msg,
                message_type="clarification",
                suggested_responses=suggestions,
            )
            self._store.save_execution_logs(uid=uid, decision_id=decision_id, logs=logs)
            self._store.save_analysis_snapshot(
                uid=uid,
                decision_id=decision_id,
                title=record.title,
                decision_category=updated_profile.decision_category.value,
                status="inProgress",
                stage="contextGathering",
                decision_profile=updated_profile,
                consequence_report=record.consequence_report,
                verdict_report=record.latest_verdict,
                response_dto=dto,
                request_id=request_id,
            )
            return dto

        # Selective rerun check for Consequence Agent
        need_consequence = record.consequence_report is None or _consequence_inputs_changed(
            record.decision_profile, updated_profile
        )

        consequence, verdict = self._run_consequence_and_decision(
            uid=uid,
            decision_id=decision_id,
            original_decision=original_decision,
            profile=updated_profile,
            followups=followups,
            existing_consequence=record.consequence_report,
            previous_verdict=record.latest_verdict,
            force_consequence=need_consequence,
            is_final=False,
            deep_mode=deep_mode,
            logs=logs,
            agents_executed=agents_executed,
        )

        scenarios = map_alternatives_to_scenarios(consequence)
        report_dto = map_verdict_to_report_dto(verdict, scenarios)
        assistant_msg = format_progressive_verdict_message(
            profile=updated_profile,
            consequence=consequence,
            verdict=verdict,
            is_followup=True,
            is_final=False,
        )
        suggestions = self._build_stage_suggestions(updated_profile, is_final=False)

        dto = OrchestratorResponseDTO(
            decision_id=decision_id,
            title=record.title,
            decision_category=updated_profile.decision_category.value,
            status="inProgress",
            stage="comparingFutures",
            assistant_message=assistant_msg,
            suggested_responses=suggestions,
            clarification_questions=list(updated_profile.clarification_questions),
            current_verdict=verdict.verdict.value,
            scenarios=scenarios,
            report=report_dto,
            agents_executed=agents_executed,
        )

        self._store.append_message(
            uid=uid,
            decision_id=decision_id,
            message_id=f"msg_{uuid.uuid4().hex[:12]}_p",
            sender="parallel",
            text=assistant_msg,
            message_type="updated_verdict",
            suggested_responses=suggestions,
        )
        self._store.save_execution_logs(uid=uid, decision_id=decision_id, logs=logs)
        report_id, report_version = self._store.save_analysis_snapshot(
            uid=uid,
            decision_id=decision_id,
            title=record.title,
            decision_category=updated_profile.decision_category.value,
            status="inProgress",
            stage="comparingFutures",
            decision_profile=updated_profile,
            consequence_report=consequence,
            verdict_report=verdict,
            response_dto=dto,
            request_id=request_id,
        )
        return dto.model_copy(
            update={"report_id": report_id, "report_version": report_version or None}
        )

    def generate_final_report(
        self,
        *,
        uid: str,
        decision_id: str,
        request_id: Optional[str] = None,
        user_trigger_message: Optional[str] = None,
    ) -> OrchestratorResponseDTO:
        if request_id:
            cached = self._store.get_idempotent_response(uid, decision_id, request_id)
            if cached is not None:
                return cached

        record = self._load_owned_decision(uid, decision_id)

        if user_trigger_message:
            self._store.append_message(
                uid=uid,
                decision_id=decision_id,
                message_id=f"msg_{uuid.uuid4().hex[:12]}_u",
                sender="user",
                text=user_trigger_message,
                message_type="final_report_request",
            )

        logs: List[ExecutionLog] = []
        agents_executed: List[str] = []
        original_decision = record.original_input or record.title

        profile = record.decision_profile
        if profile is None:
            u_res = self._understanding.run(
                decision_id=decision_id,
                raw_input=UnderstandingInput(
                    original_decision=original_decision,
                    follow_up_messages=record.user_messages[1:],
                ),
            )
            logs.append(u_res.execution_log)
            agents_executed.append(self._understanding.agent_name)
            profile = u_res.output
        else:
            logs.append(
                _skipped_log(
                    decision_id,
                    self._understanding.agent_name,
                    "Reusing stored DecisionProfile for final report",
                    self._model_name,
                )
            )

        consequence, verdict = self._run_consequence_and_decision(
            uid=uid,
            decision_id=decision_id,
            original_decision=original_decision,
            profile=profile,
            followups=record.user_messages,
            existing_consequence=record.consequence_report,
            previous_verdict=record.latest_verdict,
            force_consequence=record.consequence_report is None,
            is_final=True,
            deep_mode=True,
            logs=logs,
            agents_executed=agents_executed,
        )

        scenarios = map_alternatives_to_scenarios(consequence)
        report_dto = map_verdict_to_report_dto(verdict, scenarios)
        assistant_msg = format_progressive_verdict_message(
            profile=profile,
            consequence=consequence,
            verdict=verdict,
            is_followup=bool(record.latest_verdict),
            is_final=True,
        )
        suggestions = ["Open final decision report"]

        dto = OrchestratorResponseDTO(
            decision_id=decision_id,
            title=record.title,
            decision_category=profile.decision_category.value,
            status="completed",
            stage="finalReport",
            assistant_message=assistant_msg,
            suggested_responses=suggestions,
            clarification_questions=[],
            current_verdict=verdict.verdict.value,
            scenarios=scenarios,
            report=report_dto,
            agents_executed=agents_executed,
        )

        self._store.append_message(
            uid=uid,
            decision_id=decision_id,
            message_id=f"msg_{uuid.uuid4().hex[:12]}_p",
            sender="parallel",
            text=assistant_msg,
            message_type="final_report",
            suggested_responses=suggestions,
        )
        self._store.save_execution_logs(uid=uid, decision_id=decision_id, logs=logs)
        report_id, report_version = self._store.save_analysis_snapshot(
            uid=uid,
            decision_id=decision_id,
            title=record.title,
            decision_category=profile.decision_category.value,
            status="completed",
            stage="finalReport",
            decision_profile=profile,
            consequence_report=consequence,
            verdict_report=verdict,
            response_dto=dto,
            request_id=request_id,
        )
        return dto.model_copy(
            update={"report_id": report_id, "report_version": report_version or None}
        )

    def _load_owned_decision(self, uid: str, decision_id: str) -> StoredDecisionRecord:
        record = self._store.get_decision(uid, decision_id)
        if record is None:
            raise LookupError(f"Decision '{decision_id}' not found.")
        assert_decision_ownership(uid, record.owner_uid)
        return record

    def _run_consequence_and_decision(
        self,
        *,
        uid: str,
        decision_id: str,
        original_decision: str,
        profile: DecisionProfile,
        followups: List[str],
        existing_consequence: Optional[ConsequenceReport],
        previous_verdict: Optional[DecisionVerdictReport],
        force_consequence: bool,
        is_final: bool,
        deep_mode: bool,
        logs: List[ExecutionLog],
        agents_executed: List[str],
    ) -> tuple[ConsequenceReport, DecisionVerdictReport]:
        try:
            if force_consequence or existing_consequence is None:
                c_res = self._consequence.run(
                    decision_id=decision_id,
                    raw_input=ConsequenceInput(
                        original_decision=original_decision,
                        decision_profile=profile,
                        additional_context=followups,
                        deep_mode=deep_mode,
                    ),
                )
                logs.append(c_res.execution_log)
                agents_executed.append(self._consequence.agent_name)
                consequence = c_res.output
            else:
                consequence = existing_consequence
                logs.append(
                    _skipped_log(
                        decision_id,
                        self._consequence.agent_name,
                        "No material changes to facts/constraints/alternatives",
                        self._model_name,
                    )
                )

            d_res = self._decision.run(
                decision_id=decision_id,
                raw_input=DecisionAgentInput(
                    original_decision=original_decision,
                    decision_profile=profile,
                    consequence_report=consequence,
                    subsequent_responses=followups,
                    previous_verdict=previous_verdict,
                    is_final_report_request=is_final,
                ),
            )
            logs.append(d_res.execution_log)
            agents_executed.append(self._decision.agent_name)
            return consequence, d_res.output
        except Exception as exc:
            if hasattr(exc, "execution_log"):
                logs.append(exc.execution_log)
                self._store.save_execution_logs(uid=uid, decision_id=decision_id, logs=logs)
            raise

    @staticmethod
    def _build_stage_suggestions(profile: DecisionProfile, *, is_final: bool) -> List[str]:
        if is_final:
            return ["Open final decision report"]
        suggestions: List[str] = ["Explore parallel futures"]
        for q in profile.clarification_questions[:1]:
            suggestions.append(q if len(q) <= 44 else "Answer clarification")
        suggestions.append("Generate final decision report")
        return suggestions[:3]
