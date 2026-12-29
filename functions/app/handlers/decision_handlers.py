"""Authenticated Cloud Function handlers with validation and safe error mapping."""

from __future__ import annotations

import logging
from typing import Any, Callable, Dict

from firebase_functions import https_fn
from pydantic import ValidationError

from app.agents.consequence_agent import ConsequenceAgent
from app.agents.decision_agent import DecisionAgent
from app.agents.understanding_agent import UnderstandingAgent
from app.config import AppConfig
from app.models.api_schemas import (
    CreateDecisionRequest,
    DeleteDecisionRequest,
    FinalReportRequest,
    FollowUpRequest,
)
from app.orchestrator.decision_orchestrator import DecisionOrchestrator
from app.repositories.firestore_repository import DecisionStore, FirestoreDecisionStore
from app.services.auth_service import (
    assert_decision_ownership,
    authenticate_callable_request,
)
from app.services.gemini_service import (
    GeminiInvalidResponseError,
    GeminiRateLimitError,
    GeminiService,
    GeminiServiceError,
    GeminiTimeoutError,
)

logger = logging.getLogger("parallel.handlers")


def build_default_orchestrator(
    *,
    store: DecisionStore | None = None,
    gemini_service: GeminiService | None = None,
) -> DecisionOrchestrator:
    """Assemble orchestrator with shared Gemini service and Firestore store."""
    config = AppConfig.from_env()
    llm = gemini_service or GeminiService(config=config)
    persistence = store or FirestoreDecisionStore()
    return DecisionOrchestrator(
        store=persistence,
        understanding_agent=UnderstandingAgent(llm),
        consequence_agent=ConsequenceAgent(llm),
        decision_agent=DecisionAgent(llm),
        model_name=config.gemini_model,
    )


def _execute_safely(action: Callable[[], Dict[str, Any]]) -> Dict[str, Any]:
    try:
        return action()
    except https_fn.HttpsError:
        raise
    except ValidationError as exc:
        logger.warning("Request validation error: %s", exc)
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            "Invalid request parameters. Please check your input and try again.",
        ) from exc
    except LookupError as exc:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.NOT_FOUND,
            str(exc),
        ) from exc
    except GeminiRateLimitError as exc:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.RESOURCE_EXHAUSTED,
            str(exc),
        ) from exc
    except GeminiTimeoutError as exc:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.DEADLINE_EXCEEDED,
            str(exc),
        ) from exc
    except GeminiInvalidResponseError as exc:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.INTERNAL,
            "The AI analysis returned an unexpected format. Please retry.",
        ) from exc
    except GeminiServiceError as exc:
        code = (
            https_fn.FunctionsErrorCode.UNAVAILABLE
            if exc.retryable
            else https_fn.FunctionsErrorCode.INTERNAL
        )
        raise https_fn.HttpsError(
            code,
            "Unable to complete AI analysis right now. Please try again.",
        ) from exc
    except Exception as exc:
        logger.exception("Unhandled error in decision handler")
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.INTERNAL,
            "An unexpected server error occurred. Please try again.",
        ) from exc


def handle_start_decision(
    req: https_fn.CallableRequest[Any],
    *,
    orchestrator_factory: Callable[[], DecisionOrchestrator] = build_default_orchestrator,
) -> Dict[str, Any]:
    user = authenticate_callable_request(req)

    def _run() -> Dict[str, Any]:
        payload = CreateDecisionRequest.model_validate(req.data or {})
        orchestrator = orchestrator_factory()
        result = orchestrator.start_decision(
            uid=user.uid,
            email=user.email,
            display_name=user.name,
            decision_text=payload.decision_text,
            decision_id=payload.decision_id,
            request_id=payload.request_id,
            deep_mode=payload.deep_mode,
        )
        return result.model_dump()

    return _execute_safely(_run)


def handle_submit_followup(
    req: https_fn.CallableRequest[Any],
    *,
    orchestrator_factory: Callable[[], DecisionOrchestrator] = build_default_orchestrator,
) -> Dict[str, Any]:
    user = authenticate_callable_request(req)

    def _run() -> Dict[str, Any]:
        payload = FollowUpRequest.model_validate(req.data or {})
        orchestrator = orchestrator_factory()
        result = orchestrator.process_followup(
            uid=user.uid,
            decision_id=payload.decision_id,
            message_text=payload.message_text,
            request_id=payload.request_id,
            deep_mode=payload.deep_mode,
        )
        return result.model_dump()

    return _execute_safely(_run)


def handle_generate_final_report(
    req: https_fn.CallableRequest[Any],
    *,
    orchestrator_factory: Callable[[], DecisionOrchestrator] = build_default_orchestrator,
) -> Dict[str, Any]:
    user = authenticate_callable_request(req)

    def _run() -> Dict[str, Any]:
        payload = FinalReportRequest.model_validate(req.data or {})
        orchestrator = orchestrator_factory()
        result = orchestrator.generate_final_report(
            uid=user.uid,
            decision_id=payload.decision_id,
            request_id=payload.request_id,
        )
        return result.model_dump()

    return _execute_safely(_run)


def handle_delete_decision(
    req: https_fn.CallableRequest[Any],
    *,
    store_factory: Callable[[], Any] = FirestoreDecisionStore,
) -> Dict[str, Any]:
    user = authenticate_callable_request(req)

    def _run() -> Dict[str, Any]:
        payload = DeleteDecisionRequest.model_validate(req.data or {})
        store = store_factory()
        existing = store.get_decision(user.uid, payload.decision_id)
        if existing is None:
            raise LookupError(f"Decision '{payload.decision_id}' was not found.")
        assert_decision_ownership(user.uid, existing.owner_uid)
        store.delete_decision(user.uid, payload.decision_id)
        return {"deleted": True, "decision_id": payload.decision_id}

    return _execute_safely(_run)
