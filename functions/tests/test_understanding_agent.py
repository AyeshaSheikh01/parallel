"""Unit tests for Agent 1 — Understanding Agent."""

from __future__ import annotations

import pytest

from app.agents.understanding_agent import UnderstandingAgent
from app.models.agent_schemas import (
    DecisionCategoryEnum,
    DecisionProfile,
    ReadinessStatus,
    UnderstandingInput,
)
from app.models.execution_log import ExecutionStatus
from tests.conftest import MockStructuredLLMClient, make_sample_profile


def test_simple_decision_understanding() -> None:
    expected = make_sample_profile(
        summary="Accepting a paid summer software engineering internship",
        category=DecisionCategoryEnum.CAREER,
        readiness=ReadinessStatus.ENOUGH_INFORMATION,
        questions=[],
        missing=[],
    )
    llm = MockStructuredLLMClient(lambda *_: expected)
    agent = UnderstandingAgent(llm)

    result = agent.run(
        decision_id="dec_1",
        raw_input=UnderstandingInput(
            original_decision="Should I accept a paid 10-week software internship this summer?"
        ),
    )

    assert result.output.decision_category == DecisionCategoryEnum.CAREER
    assert result.output.readiness_status == ReadinessStatus.ENOUGH_INFORMATION
    assert result.execution_log.status == ExecutionStatus.SUCCEEDED
    assert result.execution_log.token_usage.total_tokens == 400


def test_complex_decision_with_multiple_priorities_and_alternatives() -> None:
    expected = make_sample_profile(
        priorities=["Research depth", "Financial independence", "Family proximity"],
        alternatives=[
            "Move to Islamabad",
            "Stay in current city",
            "Start locally and transfer",
        ],
        readiness=ReadinessStatus.MORE_INFORMATION_HELPFUL,
    )
    llm = MockStructuredLLMClient(lambda *_: expected)
    agent = UnderstandingAgent(llm)

    result = agent.run(
        decision_id="dec_2",
        raw_input=UnderstandingInput(
            original_decision=(
                "I'm thinking about moving to Islamabad for university, but my parents "
                "worry about rent and I also value staying close to home."
            )
        ),
    )

    assert len(result.output.priorities) == 3
    assert len(result.output.alternatives) == 3
    assert result.output.readiness_status == ReadinessStatus.MORE_INFORMATION_HELPFUL


def test_ambiguous_missing_information_decision() -> None:
    expected = make_sample_profile(
        summary="Unclear life or career change",
        category=DecisionCategoryEnum.PERSONAL,
        readiness=ReadinessStatus.CRITICAL_INFORMATION_MISSING,
        alternatives=[],
        missing=["What options are being compared", "Primary goal"],
        questions=[
            "What specific options are you deciding between?",
            "What timeline are you working with?",
        ],
    )
    llm = MockStructuredLLMClient(lambda *_: expected)
    agent = UnderstandingAgent(llm)

    result = agent.run(
        decision_id="dec_3",
        raw_input=UnderstandingInput(original_decision="I don't know what I should do next."),
    )

    assert result.output.readiness_status == ReadinessStatus.CRITICAL_INFORMATION_MISSING
    assert 1 <= len(result.output.clarification_questions) <= 3


def test_question_count_capped_at_three_by_schema() -> None:
    profile = DecisionProfile(
        decision_summary="Choosing between two job offers",
        decision_category=DecisionCategoryEnum.CAREER,
        clarification_questions=["Q1?", "Q2?", "Q3?", "Q4?"],  # type: ignore[arg-type]
        readiness_status=ReadinessStatus.MORE_INFORMATION_HELPFUL,
    )
    assert len(profile.clarification_questions) == 3


def test_invalid_short_input_rejected_before_llm_call() -> None:
    llm = MockStructuredLLMClient(lambda *_: make_sample_profile())
    agent = UnderstandingAgent(llm)

    with pytest.raises(Exception):
        agent.run(decision_id="dec_bad", raw_input={"original_decision": "hi"})
    assert len(llm.calls) == 0
