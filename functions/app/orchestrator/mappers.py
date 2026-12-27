"""Mappers between backend multi-agent outputs and Flutter-compatible DTOs."""

from __future__ import annotations

from typing import List, Optional

from app.models.agent_schemas import (
    ConsequenceReport,
    DecisionProfile,
    DecisionVerdictReport,
)
from app.models.api_schemas import DecisionReportDTO, ScenarioPathDTO


def map_alternatives_to_scenarios(
    consequence_report: Optional[ConsequenceReport],
) -> List[ScenarioPathDTO]:
    """Convert Agent 2 alternatives into Flutter ScenarioPath DTOs."""
    if consequence_report is None:
        return []

    scenarios: List[ScenarioPathDTO] = []
    for idx, alt in enumerate(consequence_report.alternatives_analysis, start=1):
        code = alt.code.strip() or f"Path {chr(64 + idx)}"
        slug = code.lower().replace(" ", "_")
        scenarios.append(
            ScenarioPathDTO(
                id=f"path_{idx}_{slug}",
                code=code,
                title=alt.title,
                subtitle=alt.subtitle,
                description=alt.description,
                advantages=list(alt.advantages),
                disadvantages=list(alt.disadvantages),
                risks=list(alt.risks),
                short_term_implications=alt.short_term_effects
                or "Short-term transition depends on verifying key logistics.",
                long_term_possibilities=alt.long_term_effects
                or "Long-term outcome depends on how priorities evolve.",
                financial_considerations=alt.financial_considerations
                or "Verify concrete costs and buffers before committing.",
                career_implications=alt.career_or_academic_implications
                or "Evaluate alignment with your medium-term skill and career trajectory.",
                personal_considerations=alt.personal_and_family_considerations
                or "Consider day-to-day support, lifestyle, and energy trade-offs.",
                branch_nodes=list(alt.branch_milestones)
                or [
                    "Verify key assumptions",
                    "Execute initial milestone",
                    "Re-evaluate fit",
                ],
            )
        )
    return scenarios


def map_verdict_to_report_dto(
    verdict_report: Optional[DecisionVerdictReport],
    scenarios: List[ScenarioPathDTO],
) -> Optional[DecisionReportDTO]:
    """Convert Agent 3 output into Flutter DecisionReport DTO."""
    if verdict_report is None:
        return None

    final = verdict_report.final_report
    options_explored = [f"{s.code} — {s.title}: {s.subtitle}" for s in scenarios]
    if not options_explored:
        options_explored = final.advantages[:2] or ["Primary decision path evaluated"]

    comparison_summary = final.comparison_summary.strip() or verdict_report.reasoning
    if verdict_report.key_tradeoffs:
        comparison_summary = (
            f"{comparison_summary}\n\nKey trade-offs: "
            + "; ".join(verdict_report.key_tradeoffs[:3])
        )

    best_fit_title = (
        final.best_fit_path_title.strip()
        or f"{verdict_report.verdict.value}"
    )

    rationale_parts = [
        f"Verdict: {verdict_report.verdict.value} (Confidence: {verdict_report.confidence_level.value})",
        verdict_report.verdict_summary,
    ]
    if verdict_report.conditions:
        rationale_parts.append(
            "Key conditions: " + "; ".join(verdict_report.conditions[:3])
        )
    if verdict_report.strongest_counterarguments:
        rationale_parts.append(
            "Strongest counterargument: " + verdict_report.strongest_counterarguments[0]
        )

    key_risks = list(final.major_risks)
    for unc in final.remaining_uncertainties:
        if unc not in key_risks:
            key_risks.append(f"Uncertainty: {unc}")

    return DecisionReportDTO(
        decision_summary=final.decision_summary,
        options_explored=options_explored,
        comparison_summary=comparison_summary,
        best_fit_path_title=best_fit_title,
        best_fit_rationale="\n\n".join(rationale_parts),
        key_risks=key_risks,
        next_steps=list(final.recommended_next_steps or verdict_report.recommended_next_steps),
        verdict=verdict_report.verdict.value,
        confidence_level=verdict_report.confidence_level.value,
        remaining_uncertainties=list(final.remaining_uncertainties),
    )


def format_clarification_message(profile: DecisionProfile) -> str:
    """Format Agent 1 questions concisely without sounding like a generic chatbot."""
    lines = [
        f"Here is what I understand so far: {profile.decision_summary}",
        "",
        "Before mapping consequences and an initial assessment, a couple of details would materially change the analysis:",
    ]
    for i, q in enumerate(profile.clarification_questions, start=1):
        lines.append(f"{i}. {q}")
    return "\n".join(lines)


def format_progressive_verdict_message(
    *,
    profile: DecisionProfile,
    consequence: ConsequenceReport,
    verdict: DecisionVerdictReport,
    is_followup: bool,
    is_final: bool,
) -> str:
    """Format a concise, transparent user-facing synthesis for Stage 1, 2, or 3."""
    if is_final:
        header = f"Final Assessment — {verdict.verdict.value}"
    elif is_followup:
        header = f"Updated Assessment — {verdict.verdict.value}"
    else:
        header = f"Initial Assessment — {verdict.verdict.value}"

    parts = [header, verdict.verdict_summary]

    if is_followup and verdict.change_explanation:
        parts.append(f"Impact of your update: {verdict.change_explanation}")

    if verdict.strongest_supporting_factors:
        parts.append(
            "What favours this path:\n• " + "\n• ".join(verdict.strongest_supporting_factors[:2])
        )
    if verdict.strongest_counterarguments:
        parts.append(
            "Main caution / counterargument:\n• " + "\n• ".join(verdict.strongest_counterarguments[:2])
        )
    if consequence.important_uncertainties:
        parts.append(
            "Key unresolved uncertainties:\n• " + "\n• ".join(consequence.important_uncertainties[:2])
        )

    if not is_final and profile.clarification_questions:
        parts.append(
            "To sharpen this further, you can answer:\n• "
            + "\n• ".join(profile.clarification_questions[:2])
        )

    return "\n\n".join(parts)
