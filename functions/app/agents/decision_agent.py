"""Agent 3 — Decision Agent."""

from __future__ import annotations

from app.agents.base_agent import BaseParallelAgent
from app.models.agent_schemas import DecisionAgentInput, DecisionVerdictReport
from app.prompts.decision_prompt import (
    DECISION_PROMPT_VERSION,
    DECISION_SYSTEM_PROMPT,
    build_decision_user_prompt,
)


class DecisionAgent(BaseParallelAgent[DecisionAgentInput, DecisionVerdictReport]):
    agent_name = "decision_agent"
    prompt_version = DECISION_PROMPT_VERSION
    system_prompt = DECISION_SYSTEM_PROMPT
    input_model = DecisionAgentInput
    output_model = DecisionVerdictReport
    temperature = 0.2

    def build_user_prompt(self, payload: DecisionAgentInput) -> str:
        return build_decision_user_prompt(
            original_decision=payload.original_decision,
            decision_profile=payload.decision_profile,
            consequence_report=payload.consequence_report,
            subsequent_responses=payload.subsequent_responses,
            previous_verdict=payload.previous_verdict,
            is_final_report_request=payload.is_final_report_request,
        )

    def summarize_input(self, payload: DecisionAgentInput) -> str:
        return (
            f"is_final={payload.is_final_report_request}, "
            f"subsequent_responses={len(payload.subsequent_responses)}, "
            f"had_previous_verdict={payload.previous_verdict is not None}"
        )

    def summarize_output(self, output: DecisionVerdictReport) -> str:
        return (
            f"verdict={output.verdict.value}, "
            f"confidence={output.confidence_level.value}, "
            f"changed={output.verdict_changed_from_previous}"
        )
