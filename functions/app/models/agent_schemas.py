"""Structured input and output schemas for the three Parallel AI agents."""

from __future__ import annotations

from enum import Enum
from typing import List, Optional

from pydantic import BaseModel, ConfigDict, Field, field_validator


class DecisionCategoryEnum(str, Enum):
    EDUCATION = "education"
    CAREER = "career"
    RELOCATION = "relocation"
    FINANCE = "finance"
    RELATIONSHIPS = "relationships"
    PERSONAL = "personal"


class ReadinessStatus(str, Enum):
    ENOUGH_INFORMATION = "enough_information_to_begin_analysis"
    MORE_INFORMATION_HELPFUL = "more_information_would_materially_improve_analysis"
    CRITICAL_INFORMATION_MISSING = "critical_information_is_missing"


class ConfidenceLevel(str, Enum):
    LOW = "low"
    MODERATE = "moderate"
    HIGH = "high"


class VerdictCategory(str, Enum):
    STRONGLY_FAVOURABLE = "Strongly favourable"
    FAVOURABLE_WITH_CONDITIONS = "Favourable with conditions"
    BALANCED = "Balanced / depends on priorities"
    UNFAVOURABLE = "Unfavourable"
    INSUFFICIENT_INFORMATION = "Insufficient information"


# ---------------------------------------------------------------------------
# AGENT 1: Understanding Agent
# ---------------------------------------------------------------------------


class UnderstandingInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    original_decision: str = Field(min_length=3, max_length=4000)
    follow_up_messages: List[str] = Field(default_factory=list)
    existing_profile: Optional["DecisionProfile"] = None


class DecisionProfile(BaseModel):
    model_config = ConfigDict(extra="forbid")

    decision_summary: str = Field(
        min_length=5,
        description="Concise neutral summary of the core decision the user is considering.",
    )
    decision_category: DecisionCategoryEnum = Field(
        description="Primary category of the decision."
    )
    reasons: List[str] = Field(
        default_factory=list,
        description="User-stated reasons motivating this decision.",
    )
    goals: List[str] = Field(
        default_factory=list,
        description="Short- or long-term goals the user hopes to achieve.",
    )
    priorities: List[str] = Field(
        default_factory=list,
        description="Personal priorities or values expressed by the user.",
    )
    circumstances: List[str] = Field(
        default_factory=list,
        description="Relevant current facts about the user's situation.",
    )
    constraints: List[str] = Field(
        default_factory=list,
        description="Relevant financial, academic, career, family, or time constraints.",
    )
    alternatives: List[str] = Field(
        default_factory=list,
        description="Realistic options or alternatives available to the user.",
    )
    missing_information: List[str] = Field(
        default_factory=list,
        description="Genuinely important unknowns that could materially alter the analysis.",
    )
    clarification_questions: List[str] = Field(
        default_factory=list,
        max_length=3,
        description="Up to 3 high-value clarification questions; empty if not needed.",
    )
    readiness_status: ReadinessStatus = Field(
        description="Whether enough information exists to proceed with analysis."
    )

    @field_validator("clarification_questions", mode="before")
    @classmethod
    def _cap_questions(cls, value: object) -> object:
        if not isinstance(value, list):
            return value
        cleaned = [str(item).strip() for item in value if item and str(item).strip()]
        return cleaned[:3]


# ---------------------------------------------------------------------------
# AGENT 2: Consequence Agent
# ---------------------------------------------------------------------------


class DimensionAnalysis(BaseModel):
    model_config = ConfigDict(extra="forbid")

    dimension: str = Field(description="Relevant life dimension, e.g. Academic, Financial, Career, Personal.")
    benefits: List[str] = Field(default_factory=list)
    challenges: List[str] = Field(default_factory=list)
    risks: List[str] = Field(default_factory=list)
    uncertainties: List[str] = Field(default_factory=list)
    conditions_that_improve_outcome: List[str] = Field(default_factory=list)
    conditions_that_worsen_outcome: List[str] = Field(default_factory=list)


class AlternativeAnalysis(BaseModel):
    model_config = ConfigDict(extra="forbid")

    code: str = Field(description="Short label such as Path A, Path B, Path C.")
    title: str = Field(min_length=2)
    subtitle: str = Field(min_length=2)
    description: str = Field(min_length=5)
    advantages: List[str] = Field(default_factory=list)
    disadvantages: List[str] = Field(default_factory=list)
    risks: List[str] = Field(default_factory=list)
    short_term_effects: str = Field(default="")
    long_term_effects: str = Field(default="")
    financial_considerations: str = Field(default="")
    career_or_academic_implications: str = Field(default="")
    personal_and_family_considerations: str = Field(default="")
    branch_milestones: List[str] = Field(default_factory=list, max_length=4)


class ConsequenceInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    original_decision: str = Field(min_length=3)
    decision_profile: DecisionProfile
    additional_context: List[str] = Field(default_factory=list)
    deep_mode: bool = True


class ConsequenceReport(BaseModel):
    model_config = ConfigDict(extra="forbid")

    consequence_summary: str = Field(min_length=5)
    benefits: List[str] = Field(default_factory=list)
    challenges: List[str] = Field(default_factory=list)
    risks: List[str] = Field(default_factory=list)
    opportunities: List[str] = Field(default_factory=list)
    dimension_analysis: List[DimensionAnalysis] = Field(default_factory=list)
    alternatives_analysis: List[AlternativeAnalysis] = Field(default_factory=list)
    important_uncertainties: List[str] = Field(default_factory=list)
    assumptions: List[str] = Field(default_factory=list)
    critical_missing_information: List[str] = Field(default_factory=list)
    preliminary_assessment: str = Field(min_length=5)
    assessment_confidence: ConfidenceLevel


# ---------------------------------------------------------------------------
# AGENT 3: Decision Agent
# ---------------------------------------------------------------------------


class FinalReportDocument(BaseModel):
    model_config = ConfigDict(extra="forbid")

    decision_summary: str = Field(min_length=5)
    final_verdict: VerdictCategory
    main_reasoning: str = Field(min_length=5)
    advantages: List[str] = Field(default_factory=list)
    disadvantages: List[str] = Field(default_factory=list)
    major_risks: List[str] = Field(default_factory=list)
    important_tradeoffs: List[str] = Field(default_factory=list)
    remaining_uncertainties: List[str] = Field(default_factory=list)
    recommended_next_steps: List[str] = Field(default_factory=list)
    best_fit_path_title: str = Field(default="")
    comparison_summary: str = Field(default="")


class DecisionAgentInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    original_decision: str = Field(min_length=3)
    decision_profile: DecisionProfile
    consequence_report: ConsequenceReport
    subsequent_responses: List[str] = Field(default_factory=list)
    previous_verdict: Optional["DecisionVerdictReport"] = None
    is_final_report_request: bool = False


class DecisionVerdictReport(BaseModel):
    model_config = ConfigDict(extra="forbid")

    verdict: VerdictCategory
    verdict_summary: str = Field(min_length=5)
    reasoning: str = Field(min_length=5)
    strongest_supporting_factors: List[str] = Field(default_factory=list)
    strongest_counterarguments: List[str] = Field(default_factory=list)
    key_tradeoffs: List[str] = Field(default_factory=list)
    conditions: List[str] = Field(default_factory=list)
    what_could_change_the_verdict: List[str] = Field(default_factory=list)
    recommended_next_steps: List[str] = Field(default_factory=list)
    confidence_level: ConfidenceLevel
    verdict_changed_from_previous: Optional[bool] = None
    change_explanation: Optional[str] = None
    final_report: FinalReportDocument
