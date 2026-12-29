"""API request/response models and Flutter-compatible DTO projections."""

from __future__ import annotations

from typing import List, Optional

from pydantic import BaseModel, ConfigDict, Field


class CreateDecisionRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    decision_text: str = Field(min_length=3, max_length=4000)
    decision_id: Optional[str] = Field(default=None, max_length=128)
    request_id: Optional[str] = Field(default=None, max_length=128)
    deep_mode: bool = True


class FollowUpRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    decision_id: str = Field(min_length=1, max_length=128)
    message_text: str = Field(min_length=1, max_length=4000)
    request_id: Optional[str] = Field(default=None, max_length=128)
    deep_mode: bool = True


class FinalReportRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    decision_id: str = Field(min_length=1, max_length=128)
    request_id: Optional[str] = Field(default=None, max_length=128)


class DeleteDecisionRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    decision_id: str = Field(min_length=1, max_length=128)


class ScenarioPathDTO(BaseModel):
    """Matches Flutter ScenarioPath fields so existing UI renders seamlessly."""

    id: str
    code: str
    title: str
    subtitle: str
    description: str
    advantages: List[str] = Field(default_factory=list)
    disadvantages: List[str] = Field(default_factory=list)
    risks: List[str] = Field(default_factory=list)
    short_term_implications: str = ""
    long_term_possibilities: str = ""
    financial_considerations: str = ""
    career_implications: str = ""
    personal_considerations: str = ""
    branch_nodes: List[str] = Field(default_factory=list)


class DecisionReportDTO(BaseModel):
    """Matches Flutter DecisionReport fields plus structured verdict metadata."""

    decision_summary: str
    options_explored: List[str] = Field(default_factory=list)
    comparison_summary: str
    best_fit_path_title: str
    best_fit_rationale: str
    key_risks: List[str] = Field(default_factory=list)
    next_steps: List[str] = Field(default_factory=list)
    verdict: str = ""
    confidence_level: str = ""
    remaining_uncertainties: List[str] = Field(default_factory=list)


class OrchestratorResponseDTO(BaseModel):
    decision_id: str
    title: str
    decision_category: str
    status: str  # "inProgress" | "completed"
    stage: str  # matches Flutter ConversationStage enum names
    assistant_message: str
    suggested_responses: List[str] = Field(default_factory=list)
    clarification_questions: List[str] = Field(default_factory=list)
    current_verdict: Optional[str] = None
    report_id: Optional[str] = None
    report_version: Optional[int] = None
    scenarios: List[ScenarioPathDTO] = Field(default_factory=list)
    report: Optional[DecisionReportDTO] = None
    agents_executed: List[str] = Field(default_factory=list)
    idempotent_replay: bool = False
