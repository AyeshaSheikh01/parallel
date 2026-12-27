"""Base class for Parallel AI agents with structured execution tracking."""

from __future__ import annotations

import logging
import uuid
from dataclasses import dataclass
from datetime import datetime, timezone
from typing import Generic, Type, TypeVar

from pydantic import BaseModel

from app.models.execution_log import ExecutionLog, ExecutionStatus
from app.services.gemini_service import StructuredLLMClient

TIn = TypeVar("TIn", bound=BaseModel)
TOut = TypeVar("TOut", bound=BaseModel)

logger = logging.getLogger("parallel.agents")


@dataclass(frozen=True)
class AgentRunResult(Generic[TOut]):
    output: TOut
    execution_log: ExecutionLog


class BaseParallelAgent(Generic[TIn, TOut]):
    """Common validation, Gemini invocation, and structured execution logging."""

    agent_name: str
    prompt_version: str
    system_prompt: str
    input_model: Type[TIn]
    output_model: Type[TOut]
    temperature: float = 0.2

    def __init__(self, llm_client: StructuredLLMClient) -> None:
        self._llm = llm_client

    def build_user_prompt(self, payload: TIn) -> str:
        raise NotImplementedError

    def summarize_input(self, payload: TIn) -> str:
        raise NotImplementedError

    def summarize_output(self, output: TOut) -> str:
        raise NotImplementedError

    def post_validate(self, payload: TIn, output: TOut) -> TOut:
        return output

    def run(self, *, decision_id: str, raw_input: TIn | dict) -> AgentRunResult[TOut]:
        validated_input = (
            raw_input
            if isinstance(raw_input, self.input_model)
            else self.input_model.model_validate(raw_input)
        )
        execution_id = f"exec_{uuid.uuid4().hex[:12]}"
        started_at = datetime.now(timezone.utc)
        input_summary = self.summarize_input(validated_input)

        logger.info(
            "[%s] Starting decision_id=%s execution_id=%s prompt_version=%s",
            self.agent_name,
            decision_id,
            execution_id,
            self.prompt_version,
        )

        try:
            user_prompt = self.build_user_prompt(validated_input)
            gemini_result = self._llm.generate_structured(
                system_instruction=self.system_prompt,
                user_prompt=user_prompt,
                response_schema=self.output_model,
                temperature=self.temperature,
            )
            output = self.post_validate(validated_input, gemini_result.data)
            completed_at = datetime.now(timezone.utc)
            output_summary = self.summarize_output(output)

            log = ExecutionLog(
                decision_id=decision_id,
                agent_name=self.agent_name,
                execution_id=execution_id,
                start_time=started_at,
                completion_time=completed_at,
                status=ExecutionStatus.SUCCEEDED,
                input_summary=input_summary,
                output_summary=output_summary,
                model_identifier=gemini_result.model_identifier,
                token_usage=gemini_result.token_usage,
                prompt_version=self.prompt_version,
            )
            logger.info(
                "[%s] Succeeded decision_id=%s execution_id=%s tokens=%s",
                self.agent_name,
                decision_id,
                execution_id,
                gemini_result.token_usage.total_tokens,
            )
            return AgentRunResult(output=output, execution_log=log)

        except Exception as exc:
            completed_at = datetime.now(timezone.utc)
            log = ExecutionLog(
                decision_id=decision_id,
                agent_name=self.agent_name,
                execution_id=execution_id,
                start_time=started_at,
                completion_time=completed_at,
                status=ExecutionStatus.FAILED,
                input_summary=input_summary,
                output_summary="",
                error_information=f"{type(exc).__name__}: {exc}",
                model_identifier=getattr(self._llm, "model_name", "unknown"),
                prompt_version=self.prompt_version,
            )
            logger.error(
                "[%s] Failed decision_id=%s execution_id=%s error=%s",
                self.agent_name,
                decision_id,
                execution_id,
                exc,
            )
            exc.execution_log = log  # type: ignore[attr-defined]
            raise
