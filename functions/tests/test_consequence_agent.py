"""Unit tests for Agent 2 — Consequence Agent."""

from __future__ import annotations

import pytest

from app.agents.consequence_agent import ConsequenceAgent
from app.models.agent_schemas import (
    ConfidenceLevel,
    ConsequenceInput,
    DecisionCategoryEnum,
    ReadinessStatus,
)
from tests.conftest import (
    MockStructuredLLMClient,
    make_sample_consequence,
    make_sample_profile,
)


@pytest.mark.parametrize(
    "category",
    [
        DecisionCategoryEnum.EDUCATION,
        DecisionCategoryEnum.FINANCE,
        DecisionCategoryEnum.CAREER,
        DecisionCategoryEnum.PERSONAL,
    ],
)
def test_consequence_agent_handles_core_decision_domains(
    category: DecisionCategoryEnum,
) -> None:
    profile = make_sample_profile(category=category)
    expected = make_sample_consequence(confidence=ConfidenceLevel.MODERATE)
    llm = MockStructuredLLMClient(lambda *_: expected)
    agent = ConsequenceAgent(llm)

    res = agent.run(
        decision_id=f"dec_{category.value}",
        raw_input=ConsequenceInput(
            original_decision=f"Evaluating a {category.value} decision",
            decision_profile=profile,
        ),
    )

    assert len(res.output.dimension_analysis) >= 1
    assert len(res.output.alternatives_analysis) >= 2
    assert res.execution_log.prompt_version == agent.prompt_version


def test_consequence_agent_surfaces_uncertainties_and_insufficient_info() -> None:
    profile = make_sample_profile(
        readiness=ReadinessStatus.MORE_INFORMATION_HELPFUL,
        missing=["Exact interest rate", "Emergency fund size"],
    )
    expected = make_sample_consequence(confidence=ConfidenceLevel.LOW)
    expected.critical_missing_information = ["Monthly cashflow margin"]
    llm = MockStructuredLLMClient(lambda *_: expected)
    agent = ConsequenceAgent(llm)

    res = agent.run(
        decision_id="dec_uncertain",
        raw_input=ConsequenceInput(
            original_decision="Should I take a personal loan to start a side business?",
            decision_profile=profile,
        ),
    )

    assert res.output.assessment_confidence == ConfidenceLevel.LOW
    assert res.output.important_uncertainties
    assert "Monthly cashflow margin" in res.output.critical_missing_information
