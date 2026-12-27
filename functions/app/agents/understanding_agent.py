"""Agent 1 — Understanding Agent."""

from __future__ import annotations

from app.agents.base_agent import BaseParallelAgent
from app.models.agent_schemas import DecisionProfile, UnderstandingInput
from app.prompts.understanding_prompt import (
    UNDERSTANDING_PROMPT_VERSION,
    UNDERSTANDING_SYSTEM_PROMPT,
    build_understanding_user_prompt,
)


class UnderstandingAgent(BaseParallelAgent[UnderstandingInput, DecisionProfile]):
    agent_name = "understanding_agent"
    prompt_version = UNDERSTANDING_PROMPT_VERSION
    system_prompt = UNDERSTANDING_SYSTEM_PROMPT
    input_model = UnderstandingInput
    output_model = DecisionProfile
    temperature = 0.15

    def build_user_prompt(self, payload: UnderstandingInput) -> str:
        return build_understanding_user_prompt(
            original_decision=payload.original_decision,
            follow_up_messages=payload.follow_up_messages,
            existing_profile=payload.existing_profile,
        )

    def summarize_input(self, payload: UnderstandingInput) -> str:
        return (
            f"decision_len={len(payload.original_decision)}, "
            f"follow_ups={len(payload.follow_up_messages)}, "
            f"has_existing_profile={payload.existing_profile is not None}"
        )

    def summarize_output(self, output: DecisionProfile) -> str:
        return (
            f"category={output.decision_category.value}, "
            f"readiness={output.readiness_status.value}, "
            f"alternatives={len(output.alternatives)}, "
            f"questions={len(output.clarification_questions)}"
        )
