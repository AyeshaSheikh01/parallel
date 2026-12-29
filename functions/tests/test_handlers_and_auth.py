"""Tests for auth verification, ownership enforcement, error mapping, and Gemini retries."""

from __future__ import annotations

from types import SimpleNamespace

import pytest
from firebase_functions import https_fn

from app.agents.consequence_agent import ConsequenceAgent
from app.agents.decision_agent import DecisionAgent
from app.agents.understanding_agent import UnderstandingAgent
from app.config import AppConfig
from app.handlers.decision_handlers import (
    handle_delete_decision,
    handle_generate_final_report,
    handle_start_decision,
    handle_submit_followup,
)
from app.models.agent_schemas import (
    ConsequenceReport,
    DecisionProfile,
    DecisionVerdictReport,
)
from app.orchestrator.decision_orchestrator import DecisionOrchestrator
from app.services.auth_service import verify_bearer_id_token
from app.services.gemini_service import (
    GeminiInvalidResponseError,
    GeminiService,
)
from tests.conftest import (
    InMemoryDecisionStore,
    MockStructuredLLMClient,
    make_sample_consequence,
    make_sample_profile,
    make_sample_verdict,
)


def _make_callable_req(uid: str | None, data: dict) -> SimpleNamespace:
    auth = SimpleNamespace(uid=uid, token={"email": f"{uid}@test.local"}) if uid else None
    return SimpleNamespace(auth=auth, data=data, app=None)


def test_unauthenticated_request_rejected() -> None:
    req = _make_callable_req(None, {"decision_text": "Should I move?"})
    with pytest.raises(https_fn.HttpsError) as exc_info:
        handle_start_decision(req)  # type: ignore[arg-type]
    assert exc_info.value.code == https_fn.FunctionsErrorCode.UNAUTHENTICATED


def test_cross_user_access_denied() -> None:
    def responder(schema, _sys, _user):
        if schema is DecisionProfile:
            return make_sample_profile()
        if schema is ConsequenceReport:
            return make_sample_consequence()
        return make_sample_verdict()

    store = InMemoryDecisionStore()
    llm = MockStructuredLLMClient(responder)
    orch = DecisionOrchestrator(
        store=store,
        understanding_agent=UnderstandingAgent(llm),
        consequence_agent=ConsequenceAgent(llm),
        decision_agent=DecisionAgent(llm),
    )

    owner_req = _make_callable_req(
        "user_owner",
        {"decision_text": "Should I move to Islamabad?", "decision_id": "dec_shared"},
    )
    handle_start_decision(owner_req, orchestrator_factory=lambda: orch)  # type: ignore[arg-type]

    attacker_req = _make_callable_req(
        "user_attacker",
        {"decision_id": "dec_shared", "message_text": "Let me read this"},
    )
    with pytest.raises(https_fn.HttpsError) as exc_info:
        handle_submit_followup(attacker_req, orchestrator_factory=lambda: orch)  # type: ignore[arg-type]
    assert exc_info.value.code == https_fn.FunctionsErrorCode.PERMISSION_DENIED


def test_invalid_payload_returns_invalid_argument() -> None:
    req = _make_callable_req("user_1", {"decision_text": "a"})
    with pytest.raises(https_fn.HttpsError) as exc_info:
        handle_start_decision(req)  # type: ignore[arg-type]
    assert exc_info.value.code == https_fn.FunctionsErrorCode.INVALID_ARGUMENT


def test_missing_decision_returns_not_found() -> None:
    store = InMemoryDecisionStore()
    llm = MockStructuredLLMClient(lambda *_: make_sample_profile())
    orch = DecisionOrchestrator(
        store=store,
        understanding_agent=UnderstandingAgent(llm),
        consequence_agent=ConsequenceAgent(llm),
        decision_agent=DecisionAgent(llm),
    )
    req = _make_callable_req("user_1", {"decision_id": "nonexistent"})
    with pytest.raises(https_fn.HttpsError) as exc_info:
        handle_generate_final_report(req, orchestrator_factory=lambda: orch)  # type: ignore[arg-type]
    assert exc_info.value.code == https_fn.FunctionsErrorCode.NOT_FOUND


def test_verify_bearer_id_token_valid_and_invalid() -> None:
    user = verify_bearer_id_token(
        "Bearer valid_token_123",
        verifier=lambda tok: {"uid": "u_99", "email": "a@b.com", "name": "Ayesha"},
    )
    assert user.uid == "u_99"
    assert user.email == "a@b.com"

    with pytest.raises(https_fn.HttpsError) as missing_exc:
        verify_bearer_id_token(None)
    assert missing_exc.value.code == https_fn.FunctionsErrorCode.UNAUTHENTICATED


def test_gemini_service_retries_on_invalid_json_then_succeeds(monkeypatch) -> None:
    monkeypatch.setattr("app.services.gemini_service.time.sleep", lambda _: None)
    attempts = {"count": 0}

    class FakeModels:
        def generate_content(self, **_kwargs):
            attempts["count"] += 1
            if attempts["count"] == 1:
                return SimpleNamespace(text="{not valid json", parsed=None, usage_metadata=None)
            return SimpleNamespace(
                text=make_sample_profile().model_dump_json(),
                parsed=None,
                usage_metadata=SimpleNamespace(
                    prompt_token_count=100,
                    candidates_token_count=90,
                    total_token_count=190,
                ),
            )

    fake_client = SimpleNamespace(models=FakeModels())
    svc = GeminiService(
        config=AppConfig(
            gemini_model="gemini-3.8-flash",
            gemini_timeout_seconds=10.0,
            gemini_max_retries=2,
            environment="test",
            enforce_app_check=False,
            region="us-central1",
        ),
        client=fake_client,  # type: ignore[arg-type]
    )

    res = svc.generate_structured(
        system_instruction="sys",
        user_prompt="user",
        response_schema=DecisionProfile,
    )
    assert attempts["count"] == 2
    assert res.token_usage.total_tokens == 190


def test_gemini_service_exhausts_retries_on_bad_json(monkeypatch) -> None:
    monkeypatch.setattr("app.services.gemini_service.time.sleep", lambda _: None)

    class FakeModels:
        def generate_content(self, **_kwargs):
            return SimpleNamespace(text="bad", parsed=None, usage_metadata=None)

    svc = GeminiService(
        config=AppConfig(
            gemini_model="gemini-3.8-flash",
            gemini_timeout_seconds=10.0,
            gemini_max_retries=1,
            environment="test",
            enforce_app_check=False,
            region="us-central1",
        ),
        client=SimpleNamespace(models=FakeModels()),  # type: ignore[arg-type]
    )

    with pytest.raises(GeminiInvalidResponseError):
        svc.generate_structured(
            system_instruction="sys",
            user_prompt="user",
            response_schema=DecisionProfile,
        )


def test_delete_decision_removes_all_subcollections_and_enforces_ownership() -> None:
    def responder(schema, _sys, _user):
        if schema is DecisionProfile:
            return make_sample_profile()
        if schema is ConsequenceReport:
            return make_sample_consequence()
        return make_sample_verdict()

    store = InMemoryDecisionStore()
    llm = MockStructuredLLMClient(responder)
    orch = DecisionOrchestrator(
        store=store,
        understanding_agent=UnderstandingAgent(llm),
        consequence_agent=ConsequenceAgent(llm),
        decision_agent=DecisionAgent(llm),
    )

    owner_req = _make_callable_req(
        "user_owner",
        {
            "decision_text": "Should I move to Islamabad?",
            "decision_id": "dec_to_delete",
            "request_id": "req_1",
        },
    )
    handle_start_decision(owner_req, orchestrator_factory=lambda: orch)  # type: ignore[arg-type]

    assert "dec_to_delete" in store.decisions
    assert store.messages["dec_to_delete"]
    assert store.reports["dec_to_delete"]
    assert store.execution_logs["dec_to_delete"]
    assert "user_owner:dec_to_delete:req_1" in store.idempotency

    # Unauthenticated rejected
    with pytest.raises(https_fn.HttpsError) as unauth_exc:
        handle_delete_decision(
            _make_callable_req(None, {"decision_id": "dec_to_delete"}),  # type: ignore[arg-type]
            store_factory=lambda: store,
        )
    assert unauth_exc.value.code == https_fn.FunctionsErrorCode.UNAUTHENTICATED

    # Cross-user rejected
    with pytest.raises(https_fn.HttpsError) as perm_exc:
        handle_delete_decision(
            _make_callable_req("user_attacker", {"decision_id": "dec_to_delete"}),  # type: ignore[arg-type]
            store_factory=lambda: store,
        )
    assert perm_exc.value.code == https_fn.FunctionsErrorCode.PERMISSION_DENIED
    assert "dec_to_delete" in store.decisions

    # Owner deletion succeeds and removes all subcollections
    res = handle_delete_decision(
        _make_callable_req("user_owner", {"decision_id": "dec_to_delete"}),  # type: ignore[arg-type]
        store_factory=lambda: store,
    )
    assert res == {"deleted": True, "decision_id": "dec_to_delete"}
    assert "dec_to_delete" not in store.decisions
    assert "dec_to_delete" not in store.messages
    assert "dec_to_delete" not in store.reports
    assert "dec_to_delete" not in store.execution_logs
    assert "user_owner:dec_to_delete:req_1" not in store.idempotency

    # Missing decision returns NOT_FOUND
    with pytest.raises(https_fn.HttpsError) as not_found_exc:
        handle_delete_decision(
            _make_callable_req("user_owner", {"decision_id": "dec_to_delete"}),  # type: ignore[arg-type]
            store_factory=lambda: store,
        )
    assert not_found_exc.value.code == https_fn.FunctionsErrorCode.NOT_FOUND
