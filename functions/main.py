"""Firebase Cloud Functions (2nd Gen) entrypoints for Parallel."""

from __future__ import annotations

import json
from typing import Any

import firebase_admin
from firebase_functions import https_fn, options

from app.config import AppConfig, GEMINI_API_KEY_SECRET, configure_logging
from app.handlers.decision_handlers import (
    handle_delete_decision,
    handle_generate_final_report,
    handle_start_decision,
    handle_submit_followup,
)

configure_logging()

if not firebase_admin._apps:
    firebase_admin.initialize_app()

_CONFIG = AppConfig.from_env()
options.set_global_options(
    region=_CONFIG.region,
    max_instances=10,
)


@https_fn.on_call(
    secrets=[GEMINI_API_KEY_SECRET],
    timeout_sec=120,
    memory=options.MemoryOption.MB_512,
    enforce_app_check=_CONFIG.enforce_app_check,
)
def start_decision(req: https_fn.CallableRequest[Any]) -> dict[str, Any]:
    """Start a new AI decision exploration and produce an initial assessment."""
    return handle_start_decision(req)


@https_fn.on_call(
    secrets=[GEMINI_API_KEY_SECRET],
    timeout_sec=120,
    memory=options.MemoryOption.MB_512,
    enforce_app_check=_CONFIG.enforce_app_check,
)
def submit_followup(req: https_fn.CallableRequest[Any]) -> dict[str, Any]:
    """Submit additional context/answers and update the decision assessment."""
    return handle_submit_followup(req)


@https_fn.on_call(
    secrets=[GEMINI_API_KEY_SECRET],
    timeout_sec=120,
    memory=options.MemoryOption.MB_512,
    enforce_app_check=_CONFIG.enforce_app_check,
)
def generate_final_report(req: https_fn.CallableRequest[Any]) -> dict[str, Any]:
    """Synthesize and persist a Stage 3 final decision report."""
    return handle_generate_final_report(req)


@https_fn.on_call(
    timeout_sec=60,
    memory=options.MemoryOption.MB_256,
    enforce_app_check=_CONFIG.enforce_app_check,
)
def delete_decision(req: https_fn.CallableRequest[Any]) -> dict[str, Any]:
    """Delete an owned decision and all server-managed subcollections."""
    return handle_delete_decision(req)


@https_fn.on_request()
def health_check(req: https_fn.Request) -> https_fn.Response:
    """Lightweight health check endpoint exposing only non-sensitive metadata."""
    body = {
        "status": "ok",
        "service": "parallel-backend",
        "model": _CONFIG.gemini_model,
        "environment": _CONFIG.environment,
    }
    return https_fn.Response(
        json.dumps(body),
        status=200,
        headers={"Content-Type": "application/json"},
    )
