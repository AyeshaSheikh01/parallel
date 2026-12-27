"""Shared Gemini API service using google-genai with structured JSON output and retries."""

from __future__ import annotations

import logging
import os
import time
from dataclasses import dataclass
from typing import Generic, Optional, Protocol, Type, TypeVar

from google import genai
from google.genai import errors as genai_errors
from google.genai import types
from pydantic import BaseModel, ValidationError

from app.config import AppConfig
from app.models.execution_log import TokenUsage

logger = logging.getLogger("parallel.gemini")

TModel = TypeVar("TModel", bound=BaseModel)


class GeminiServiceError(Exception):
    """Base error for Gemini service failures (never exposes API keys)."""

    def __init__(self, message: str, *, code: str = "gemini_error", retryable: bool = False):
        super().__init__(message)
        self.code = code
        self.retryable = retryable


class GeminiRateLimitError(GeminiServiceError):
    """Raised when Gemini API returns 429 / resource exhausted."""

    def __init__(self, message: str = "AI service is temporarily busy. Please try again shortly."):
        super().__init__(message, code="rate_limit", retryable=True)


class GeminiTimeoutError(GeminiServiceError):
    """Raised when Gemini API call times out."""

    def __init__(self, message: str = "AI analysis timed out. Please try again."):
        super().__init__(message, code="timeout", retryable=True)


class GeminiInvalidResponseError(GeminiServiceError):
    """Raised when Gemini returns invalid or schema-mismatching JSON."""

    def __init__(self, message: str = "AI returned an invalid structured response."):
        super().__init__(message, code="invalid_response", retryable=False)


@dataclass(frozen=True)
class GeminiResult(Generic[TModel]):
    """Structured generation result plus model and token metadata."""

    data: TModel
    model_identifier: str
    token_usage: TokenUsage


class StructuredLLMClient(Protocol):
    """Protocol allowing clean injection of real or mocked Gemini services in tests."""

    def generate_structured(
        self,
        *,
        system_instruction: str,
        user_prompt: str,
        response_schema: Type[TModel],
        temperature: float = 0.2,
    ) -> GeminiResult[TModel]:
        ...


class GeminiService:
    """Centralized, reusable Gemini API wrapper shared by all three agents."""

    def __init__(
        self,
        *,
        config: Optional[AppConfig] = None,
        api_key: Optional[str] = None,
        client: Optional[genai.Client] = None,
    ) -> None:
        self._config = config or AppConfig.from_env()
        self._explicit_api_key = api_key
        self._client = client

    @property
    def model_name(self) -> str:
        return self._config.gemini_model

    def _get_client(self) -> genai.Client:
        if self._client is not None:
            return self._client

        api_key = (self._explicit_api_key or os.getenv("GEMINI_API_KEY", "")).strip()
        if not api_key:
            raise GeminiServiceError(
                "GEMINI_API_KEY is not configured in the server environment.",
                code="missing_api_key",
                retryable=False,
            )

        timeout_ms = int(self._config.gemini_timeout_seconds * 1000)
        self._client = genai.Client(
            api_key=api_key,
            http_options=types.HttpOptions(timeout=timeout_ms),
        )
        return self._client

    def generate_structured(
        self,
        *,
        system_instruction: str,
        user_prompt: str,
        response_schema: Type[TModel],
        temperature: float = 0.2,
    ) -> GeminiResult[TModel]:
        """Generate a validated Pydantic JSON response with bounded retries."""
        client = self._get_client()
        max_attempts = 1 + self._config.gemini_max_retries
        last_error: Optional[Exception] = None

        for attempt in range(1, max_attempts + 1):
            try:
                response = client.models.generate_content(
                    model=self._config.gemini_model,
                    contents=user_prompt,
                    config=types.GenerateContentConfig(
                        system_instruction=system_instruction,
                        response_mime_type="application/json",
                        response_schema=response_schema,
                        temperature=temperature,
                    ),
                )

                parsed = self._parse_response(response, response_schema)
                usage = self._extract_token_usage(response)
                return GeminiResult(
                    data=parsed,
                    model_identifier=self._config.gemini_model,
                    token_usage=usage,
                )

            except GeminiInvalidResponseError as exc:
                last_error = exc
                logger.warning(
                    "Invalid JSON from Gemini on attempt %d/%d: %s",
                    attempt,
                    max_attempts,
                    exc,
                )
                if attempt >= max_attempts:
                    raise
            except genai_errors.APIError as exc:
                last_error = exc
                status_code = getattr(exc, "code", None)
                logger.warning(
                    "Gemini APIError (status=%s) on attempt %d/%d",
                    status_code,
                    attempt,
                    max_attempts,
                )
                if status_code == 429:
                    if attempt >= max_attempts:
                        raise GeminiRateLimitError() from exc
                elif status_code in (408, 500, 502, 503, 504):
                    if attempt >= max_attempts:
                        raise GeminiServiceError(
                            "AI service is temporarily unavailable.",
                            code="upstream_unavailable",
                            retryable=True,
                        ) from exc
                else:
                    raise GeminiServiceError(
                        "AI request failed.",
                        code=f"api_{status_code or 'error'}",
                        retryable=False,
                    ) from exc
            except TimeoutError as exc:
                last_error = exc
                logger.warning("Gemini request timed out on attempt %d/%d", attempt, max_attempts)
                if attempt >= max_attempts:
                    raise GeminiTimeoutError() from exc
            except Exception as exc:
                last_error = exc
                err_name = type(exc).__name__.lower()
                if "timeout" in err_name or "timed out" in str(exc).lower():
                    if attempt >= max_attempts:
                        raise GeminiTimeoutError() from exc
                else:
                    logger.exception("Unexpected error during Gemini call")
                    raise GeminiServiceError(
                        "Unexpected AI service error.",
                        code="unexpected_error",
                        retryable=False,
                    ) from exc

            backoff_seconds = min(4.0, 0.75 * (2 ** (attempt - 1)))
            time.sleep(backoff_seconds)

        raise GeminiServiceError(
            f"AI generation failed after {max_attempts} attempts: {last_error}",
            code="exhausted_retries",
            retryable=False,
        )

    @staticmethod
    def _parse_response(response: object, response_schema: Type[TModel]) -> TModel:
        parsed = getattr(response, "parsed", None)
        if isinstance(parsed, response_schema):
            return parsed
        if isinstance(parsed, dict):
            try:
                return response_schema.model_validate(parsed)
            except ValidationError as exc:
                raise GeminiInvalidResponseError(f"Schema validation failed: {exc}") from exc

        raw_text = getattr(response, "text", None)
        if not raw_text or not isinstance(raw_text, str):
            raise GeminiInvalidResponseError("Empty response from Gemini.")

        try:
            return response_schema.model_validate_json(raw_text)
        except ValidationError as exc:
            raise GeminiInvalidResponseError(f"Malformed JSON output: {exc}") from exc

    @staticmethod
    def _extract_token_usage(response: object) -> TokenUsage:
        meta = getattr(response, "usage_metadata", None)
        if meta is None:
            return TokenUsage()
        return TokenUsage(
            prompt_tokens=getattr(meta, "prompt_token_count", None),
            candidates_tokens=getattr(meta, "candidates_token_count", None),
            total_tokens=getattr(meta, "total_token_count", None),
        )
