"""Centralized configuration and safe logging setup for Parallel backend."""

from __future__ import annotations

import logging
import os
from dataclasses import dataclass

from firebase_functions.params import SecretParam

GEMINI_API_KEY_SECRET = SecretParam("GEMINI_API_KEY")

DEFAULT_GEMINI_MODEL = "gemini-3.8-flash"
DEFAULT_TIMEOUT_SECONDS = 45.0
DEFAULT_MAX_RETRIES = 2


@dataclass(frozen=True)
class AppConfig:
    """Immutable runtime settings loaded from environment variables."""

    gemini_model: str
    gemini_timeout_seconds: float
    gemini_max_retries: int
    environment: str
    enforce_app_check: bool
    region: str

    @classmethod
    def from_env(cls) -> "AppConfig":
        model = os.getenv("GEMINI_MODEL", DEFAULT_GEMINI_MODEL).strip() or DEFAULT_GEMINI_MODEL
        timeout_raw = os.getenv("GEMINI_TIMEOUT_SECONDS", str(DEFAULT_TIMEOUT_SECONDS))
        retries_raw = os.getenv("GEMINI_MAX_RETRIES", str(DEFAULT_MAX_RETRIES))
        try:
            timeout = max(5.0, float(timeout_raw))
        except ValueError:
            timeout = DEFAULT_TIMEOUT_SECONDS
        try:
            retries = max(0, min(4, int(retries_raw)))
        except ValueError:
            retries = DEFAULT_MAX_RETRIES

        return cls(
            gemini_model=model,
            gemini_timeout_seconds=timeout,
            gemini_max_retries=retries,
            environment=os.getenv("PARALLEL_ENV", "production").strip().lower(),
            enforce_app_check=os.getenv("ENFORCE_APP_CHECK", "false").strip().lower() == "true",
            region=os.getenv("FUNCTION_REGION", "us-central1").strip() or "us-central1",
        )


def configure_logging() -> logging.Logger:
    """Configure structured backend logger without exposing secrets."""
    logger = logging.getLogger("parallel")
    if not logger.handlers:
        handler = logging.StreamHandler()
        formatter = logging.Formatter(
            "%(asctime)s [%(levelname)s] %(name)s: %(message)s"
        )
        handler.setFormatter(formatter)
        logger.addHandler(handler)
    level_name = os.getenv("LOG_LEVEL", "INFO").upper()
    logger.setLevel(getattr(logging, level_name, logging.INFO))
    return logger
