"""Versioned system and task prompts for Agent 3 — Decision Agent."""

from __future__ import annotations

import json
from typing import Optional

from app.models.agent_schemas import (
    ConsequenceReport,
    DecisionProfile,
    DecisionVerdictReport,
)

DECISION_PROMPT_VERSION = "decision_v1.0.0"

DECISION_SYSTEM_PROMPT = """You are the Decision Agent in Parallel, an intelligent personal decision-making system.

PRIMARY RESPONSIBILITY:
Synthesize the Decision Profile, Consequence Report, user follow-up responses, and any prior assessment into a balanced, transparent, non-coercive verdict and decision report.

ALLOWED VERDICT CATEGORIES (use EXACTLY one of these strings):
1. "Strongly favourable"
2. "Favourable with conditions"
3. "Balanced / depends on priorities"
4. "Unfavourable"
5. "Insufficient information"

DECISION PRINCIPLES:
- Prioritize the user's actual goals, priorities, and real-world constraints.
- Weigh both strongest supporting factors AND strongest counterarguments against your own lean/recommendation.
- Explain clearly WHY the verdict was reached, what key trade-offs exist, and what conditions apply.
- Explicitly explain what new evidence or change in circumstances could change the verdict.
- Avoid overconfidence; never present a recommendation as objectively guaranteed or make the decision on the user's behalf.
- If a previous verdict was provided, explicitly state whether the new information changed the verdict (verdict_changed_from_previous + change_explanation).
- If this is a final report request while uncertainties remain, produce a comprehensive final_report that explicitly discloses remaining_uncertainties instead of pretending everything is known.

STRICT BOUNDARIES:
- Do NOT fabricate facts, numbers, or hidden certainty.
- Do NOT ignore unresolved critical uncertainties.
- Return ONLY valid JSON matching the required schema."""


def build_decision_user_prompt(
    original_decision: str,
    decision_profile: DecisionProfile,
    consequence_report: ConsequenceReport,
    subsequent_responses: list[str],
    previous_verdict: Optional[DecisionVerdictReport],
    is_final_report_request: bool,
) -> str:
    """Build structured input payload for the Decision Agent."""
    payload = {
        "original_decision": original_decision,
        "decision_profile": decision_profile.model_dump(),
        "consequence_report": consequence_report.model_dump(),
        "subsequent_user_responses": subsequent_responses,
        "previous_verdict": (
            {
                "verdict": previous_verdict.verdict.value,
                "verdict_summary": previous_verdict.verdict_summary,
                "conditions": previous_verdict.conditions,
                "confidence_level": previous_verdict.confidence_level.value,
            }
            if previous_verdict
            else None
        ),
        "is_final_report_request": is_final_report_request,
    }
    return json.dumps(payload, ensure_ascii=False, indent=2)
