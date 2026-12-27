"""Unit tests for Agent 3 — Decision Agent."""

from __future__ import annotations

import pytest

from app.agents.decision_agent import DecisionAgent
from app.models.agent_schemas import (
    ConfidenceLevel,
    DecisionAgentInput,
    VerdictCategory,
)
from tests.conftest import (
    MockStructuredLLMClient,
    make_sample_consequence,
    make_sample_profile,
    make_sample_verdict,
)


@pytest.mark.parametrize(
    "verdict_category",
    [
        VerdictCategory.STRONGLY_FAVOURABLE,
        VerdictCategory.FAVOURABLE_WITH_CONDITIONS,
        VerdictCategory.BALANCED,
        VerdictCategory.UNFAVOURABLE,
        VerdictCategory.INSUFFICIENT_INFORMATION,
    ],
)
def test_decision_agent_supports_all_five_verdicts(
    verdict_category: VerdictCategory,
) -> None:
    expected = make_sample_verdict(verdict=verdict_category)
    llm = MockStructuredLLMClient(lambda *_: expected)
    agent = DecisionAgent(llm)

    res = agent.run(
        decision_id=f"dec_{verdict_category.name}",
        raw_input=DecisionAgentInput(
            original_decision="Should I move to Islamabad for university?",
            decision_profile=make_sample_profile(),
            consequence_report=make_sample_consequence(),
            is_final_report_request=True,
        ),
    )

    assert res.output.verdict == verdict_category
    assert res.output.strongest_counterarguments
    assert res.output.final_report.final_verdict == verdict_category


def test_new_information_can_change_previous_verdict() -> None:
    previous = make_sample_verdict(
        verdict=VerdictCategory.FAVOURABLE_WITH_CONDITIONS,
        confidence=ConfidenceLevel.MODERATE,
    )
    updated = make_sample_verdict(
        verdict=VerdictCategory.UNFAVOURABLE,
        confidence=ConfidenceLevel.HIGH,
        changed=True,
        change_explanation=(
            "Without financial support or scholarship, housing costs exceed your stated budget."
        ),
    )
    llm = MockStructuredLLMClient(lambda *_: updated)
    agent = DecisionAgent(llm)

    res = agent.run(
        decision_id="dec_changed",
        raw_input=DecisionAgentInput(
            original_decision="Should I move to Islamabad for university?",
            decision_profile=make_sample_profile(
                constraints=["No family funding", "Zero savings buffer"]
            ),
            consequence_report=make_sample_consequence(),
            subsequent_responses=["My family cannot fund housing and I did not get a scholarship."],
            previous_verdict=previous,
            is_final_report_request=False,
        ),
    )

    assert res.output.verdict == VerdictCategory.UNFAVOURABLE
    assert res.output.verdict_changed_from_previous is True
    assert res.output.change_explanation is not None
