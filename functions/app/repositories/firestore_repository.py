"""Firestore persistence layer and store protocol for Parallel decisions."""

from __future__ import annotations

import logging
from dataclasses import dataclass, field
from datetime import datetime, timezone
from typing import Any, Dict, List, Optional, Protocol

from firebase_admin import firestore
from google.cloud.firestore_v1 import SERVER_TIMESTAMP

from app.models.agent_schemas import (
    ConsequenceReport,
    DecisionProfile,
    DecisionVerdictReport,
)
from app.models.api_schemas import OrchestratorResponseDTO
from app.models.execution_log import ExecutionLog

logger = logging.getLogger("parallel.firestore")


@dataclass
class StoredDecisionRecord:
    """Internal snapshot of a persisted decision session."""

    decision_id: str
    owner_uid: str
    title: str
    original_input: str
    decision_category: str
    status: str
    stage: str
    user_messages: List[str] = field(default_factory=list)
    decision_profile: Optional[DecisionProfile] = None
    consequence_report: Optional[ConsequenceReport] = None
    latest_verdict: Optional[DecisionVerdictReport] = None
    report_version: int = 0
    current_report_id: Optional[str] = None
    processed_requests: Dict[str, Dict[str, Any]] = field(default_factory=dict)


class DecisionStore(Protocol):
    """Repository protocol implemented by FirestoreDecisionStore and test stores."""

    def ensure_user_doc(self, uid: str, email: Optional[str], display_name: Optional[str]) -> None: ...

    def get_decision(self, uid: str, decision_id: str) -> Optional[StoredDecisionRecord]: ...

    def get_idempotent_response(
        self, uid: str, decision_id: str, request_id: str
    ) -> Optional[OrchestratorResponseDTO]: ...

    def create_or_init_decision(
        self,
        *,
        uid: str,
        decision_id: str,
        title: str,
        original_input: str,
        decision_category: str,
    ) -> StoredDecisionRecord: ...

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
    ) -> None: ...

    def save_execution_logs(
        self, *, uid: str, decision_id: str, logs: List[ExecutionLog]
    ) -> None: ...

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
    ) -> tuple[Optional[str], int]: ...


class FirestoreDecisionStore:
    """Production Firestore implementation using users/{uid}/decisions/{decisionId}."""

    def __init__(self, client: Optional[Any] = None) -> None:
        self._client = client

    @property
    def db(self) -> Any:
        if self._client is None:
            self._client = firestore.client()
        return self._client

    def _user_ref(self, uid: str) -> Any:
        return self.db.collection("users").document(uid)

    def _decision_ref(self, uid: str, decision_id: str) -> Any:
        return self._user_ref(uid).collection("decisions").document(decision_id)

    def ensure_user_doc(
        self, uid: str, email: Optional[str], display_name: Optional[str]
    ) -> None:
        ref = self._user_ref(uid)
        snap = ref.get()
        if not snap.exists:
            ref.set(
                {
                    "uid": uid,
                    "email": email or "",
                    "display_name": display_name or "",
                    "created_at": SERVER_TIMESTAMP,
                    "updated_at": SERVER_TIMESTAMP,
                },
                merge=True,
            )

    def get_decision(self, uid: str, decision_id: str) -> Optional[StoredDecisionRecord]:
        snap = self._decision_ref(uid, decision_id).get()
        if not snap.exists:
            return None
        data = snap.to_dict() or {}

        profile_raw = data.get("latest_decision_profile")
        conseq_raw = data.get("latest_consequence_report")
        verdict_raw = data.get("latest_verdict_report")

        # Load user messages ordered chronologically for agent follow-up context
        msgs_query = (
            self._decision_ref(uid, decision_id)
            .collection("messages")
            .order_by("created_at_ms")
            .stream()
        )
        user_messages: List[str] = []
        for m in msgs_query:
            m_data = m.to_dict() or {}
            if m_data.get("sender") == "user" and m_data.get("text"):
                user_messages.append(str(m_data["text"]))

        return StoredDecisionRecord(
            decision_id=decision_id,
            owner_uid=data.get("owner_uid", uid),
            title=data.get("title", "Untitled Decision"),
            original_input=data.get("original_input", ""),
            decision_category=data.get("decision_category", "personal"),
            status=data.get("status", "inProgress"),
            stage=data.get("stage", "understanding"),
            user_messages=user_messages,
            decision_profile=(
                DecisionProfile.model_validate(profile_raw) if profile_raw else None
            ),
            consequence_report=(
                ConsequenceReport.model_validate(conseq_raw) if conseq_raw else None
            ),
            latest_verdict=(
                DecisionVerdictReport.model_validate(verdict_raw) if verdict_raw else None
            ),
            report_version=int(data.get("report_version", 0)),
            current_report_id=data.get("current_report_id"),
            processed_requests=data.get("processed_requests", {}),
        )

    def get_idempotent_response(
        self, uid: str, decision_id: str, request_id: str
    ) -> Optional[OrchestratorResponseDTO]:
        if not request_id:
            return None
        snap = self._decision_ref(uid, decision_id).collection("idempotency").document(request_id).get()
        if not snap.exists:
            return None
        payload = (snap.to_dict() or {}).get("response")
        if not payload:
            return None
        dto = OrchestratorResponseDTO.model_validate(payload)
        return dto.model_copy(update={"idempotent_replay": True})

    def create_or_init_decision(
        self,
        *,
        uid: str,
        decision_id: str,
        title: str,
        original_input: str,
        decision_category: str,
    ) -> StoredDecisionRecord:
        ref = self._decision_ref(uid, decision_id)
        snap = ref.get()
        if not snap.exists:
            ref.set(
                {
                    "decision_id": decision_id,
                    "owner_uid": uid,
                    "title": title,
                    "original_input": original_input,
                    "prompt_summary": original_input,
                    "decision_category": decision_category,
                    "status": "inProgress",
                    "stage": "understanding",
                    "created_at": SERVER_TIMESTAMP,
                    "updated_at": SERVER_TIMESTAMP,
                    "current_verdict": None,
                    "current_report_id": None,
                    "report_version": 0,
                    "revisited_count": 0,
                    "is_saved": False,
                    "scenarios": [],
                },
                merge=True,
            )
        return StoredDecisionRecord(
            decision_id=decision_id,
            owner_uid=uid,
            title=title,
            original_input=original_input,
            decision_category=decision_category,
            status="inProgress",
            stage="understanding",
        )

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
        now_ms = int(datetime.now(timezone.utc).timestamp() * 1000)
        msg_ref = self._decision_ref(uid, decision_id).collection("messages").document(message_id)
        msg_ref.set(
            {
                "id": message_id,
                "sender": sender,
                "text": text,
                "message_type": message_type,
                "suggested_responses": suggested_responses or [],
                "created_at": SERVER_TIMESTAMP,
                "created_at_ms": now_ms,
            }
        )

    def save_execution_logs(
        self, *, uid: str, decision_id: str, logs: List[ExecutionLog]
    ) -> None:
        logs_col = self._decision_ref(uid, decision_id).collection("execution_logs")
        for log in logs:
            logs_col.document(log.execution_id).set(
                {
                    **log.to_firestore_dict(),
                    "recorded_at": SERVER_TIMESTAMP,
                }
            )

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
        decision_ref = self._decision_ref(uid, decision_id)
        snap = decision_ref.get()
        current_version = int((snap.to_dict() or {}).get("report_version", 0)) if snap.exists else 0

        report_id: Optional[str] = None
        new_version = current_version
        if verdict_report is not None or consequence_report is not None:
            new_version = current_version + 1
            report_id = f"report_v{new_version}"
            decision_ref.collection("reports").document(report_id).set(
                {
                    "report_id": report_id,
                    "version": new_version,
                    "stage": stage,
                    "created_at": SERVER_TIMESTAMP,
                    "request_id": request_id,
                    "decision_profile": (
                        decision_profile.model_dump() if decision_profile else None
                    ),
                    "consequence_report": (
                        consequence_report.model_dump() if consequence_report else None
                    ),
                    "decision_verdict": (
                        verdict_report.model_dump() if verdict_report else None
                    ),
                    "report_dto": (
                        response_dto.report.model_dump() if response_dto.report else None
                    ),
                }
            )

        update_payload: Dict[str, Any] = {
            "title": title,
            "decision_category": decision_category,
            "status": status,
            "stage": stage,
            "updated_at": SERVER_TIMESTAMP,
            "scenarios": [s.model_dump() for s in response_dto.scenarios],
        }
        if decision_profile is not None:
            update_payload["latest_decision_profile"] = decision_profile.model_dump()
        if consequence_report is not None:
            update_payload["latest_consequence_report"] = consequence_report.model_dump()
        if verdict_report is not None:
            update_payload["latest_verdict_report"] = verdict_report.model_dump()
            update_payload["current_verdict"] = verdict_report.verdict.value
        if response_dto.report is not None:
            update_payload["latest_report"] = response_dto.report.model_dump()
        if report_id is not None:
            update_payload["current_report_id"] = report_id
            update_payload["report_version"] = new_version

        decision_ref.set(update_payload, merge=True)

        if request_id:
            final_dto = response_dto.model_copy(
                update={"report_id": report_id, "report_version": new_version or None}
            )
            decision_ref.collection("idempotency").document(request_id).set(
                {
                    "request_id": request_id,
                    "created_at": SERVER_TIMESTAMP,
                    "response": final_dto.model_dump(),
                }
            )

        return report_id, new_version

    def delete_decision(self, uid: str, decision_id: str) -> None:
        """Delete a decision document and all its subcollections via Admin SDK."""
        decision_ref = self._decision_ref(uid, decision_id)
        for subcollection in ("messages", "reports", "execution_logs", "idempotency"):
            docs = list(decision_ref.collection(subcollection).stream())
            for i in range(0, len(docs), 400):
                batch = self.db.batch()
                for doc in docs[i : i + 400]:
                    batch.delete(doc.reference)
                batch.commit()
        decision_ref.delete()
