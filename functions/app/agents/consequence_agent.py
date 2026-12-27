"""Agent 2 — Consequence Agent."""

from __future__ import annotations

from app.agents.base_agent import BaseParallelAgent
from app.models.agent_schemas import ConsequenceInput, ConsequenceReport
from app.prompts.consequence_prompt import (
    CONSEQUENCE_PROMPT_VERSION,
    CONSEQUENCE_SYSTEM_PROMPT,
    build_consequence_user_prompt,
)


class ConsequenceAgent(BaseParallelAgent[ConsequenceInput, ConsequenceReport]):
    agent_name = "consequence_agent"
    prompt_version = CONSEQUENCE_PROMPT_VERSION
    system_prompt = CONSEQUENCE_SYSTEM_PROMPT
    input_model = ConsequenceInput
    output_model = ConsequenceReport
    temperature = 0.25

    def build_user_prompt(self, payload: ConsequenceInput) -> str:
        return build_consequence_user_prompt(
            original_decision=payload.original_decision,
            decision_profile=payload.decision_profile,
            additional_context=payload.additional_context,
            deep_mode=payload.deep_mode,
        )

    def summarize_input(self, payload: ConsequenceInput) -> str:
        return (
            f"category={payload.decision_profile.decision_category.value}, "
            f"priorities={len(payload.decision_profile.priorities)}, "
            f"constraints={len(payload.decision_profile.constraints)}, "
            f"deep_mode={payload.deep_mode}"
        )

    def summarize_output(self, output: ConsequenceReport) -> str:
        return (
            f"dimensions={len(output.dimension_analysis)}, "
            f"alternatives={len(output.alternatives_analysis)}, "
            f"confidence={output.assessment_confidence.value}, "
            f"uncertainties={len(output.important_uncertainties)}"
        )
