"""Structured execution logging models for agent visibility and debugging."""

from __future__ import annotations

from datetime import datetime, timezone
from enum import Enum
from typing import Any, Dict, Optional

from pydantic import BaseModel, ConfigDict, Field


class ExecutionStatus(str, Enum):
    STARTED = "started"
    SUCCEEDED = "succeeded"
    FAILED = "failed"
    SKIPPED = "skipped"


class TokenUsage(BaseModel):
    model_config = ConfigDict(extra="forbid")

    prompt_tokens: Optional[int] = None
    candidates_tokens: Optional[int] = None
    total_tokens: Optional[int] = None


class ExecutionLog(BaseModel):
    """Structured trace of one agent execution without exposing secrets or private CoT."""

    model_config = ConfigDict(extra="forbid")

    decision_id: str
    agent_name: str
    execution_id: str
    start_time: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
    completion_time: Optional[datetime] = None
    status: ExecutionStatus
    input_summary: str
    output_summary: str = ""
    error_information: Optional[str] = None
    model_identifier: str
    token_usage: TokenUsage = Field(default_factory=TokenUsage)
    prompt_version: str

    def to_firestore_dict(self) -> Dict[str, Any]:
        return {
            "decision_id": self.decision_id,
            "agent_name": self.agent_name,
            "execution_id": self.execution_id,
            "start_time": self.start_time.isoformat(),
            "completion_time": (
                self.completion_time.isoformat() if self.completion_time else None
            ),
            "status": self.status.value,
            "input_summary": self.input_summary,
            "output_summary": self.output_summary,
            "error_information": self.error_information,
            "model_identifier": self.model_identifier,
            "token_usage": self.token_usage.model_dump(),
            "prompt_version": self.prompt_version,
        }
