import '../../models/decision_enums.dart';
import '../../models/scenario_path.dart';

class MockChatStep {
  final ConversationStage nextStage;
  final String response;
  final List<String> suggestedResponses;
  final bool readyForScenarios;

  const MockChatStep({
    required this.nextStage,
    required this.response,
    this.suggestedResponses = const [],
    this.readyForScenarios = false,
  });
}

class MockChatFlows {
  MockChatFlows._();

  static MockChatStep generateReply({
    required String userInput,
    required ConversationStage currentStage,
    required String decisionTitle,
  }) {
    final lower = userInput.toLowerCase();
    final isIslamabad = lower.contains('islamabad') ||
        decisionTitle.toLowerCase().contains('islamabad');

    switch (currentStage) {
      case ConversationStage.understanding:
        if (isIslamabad) {
          return const MockChatStep(
            nextStage: ConversationStage.contextGathering,
            response:
                "That's a significant decision. Before exploring different possibilities, I want to understand what's motivating this move.\n\nWhat is the biggest reason you're considering Islamabad?",
            suggestedResponses: [
              'Better university opportunities',
              'Career prospects',
              'A different environment',
              'Personal independence',
              'Something else',
            ],
          );
        }
        return const MockChatStep(
          nextStage: ConversationStage.contextGathering,
          response:
              'Thank you for sharing that. To map realistic futures rather than generic advice, let us ground this in what matters most to you.\n\nWhat outcome would make you feel proud of this choice a year from now?',
          suggestedResponses: [
            'Faster career growth',
            'Financial stability',
            'Personal independence',
            'Less stress & balance',
            'Keeping options open',
          ],
        );

      case ConversationStage.contextGathering:
        return const MockChatStep(
          nextStage: ConversationStage.decisionAnalysis,
          response:
              'Got it—that priority gives clear direction. Now let us look at your real-world constraints.\n\nWhat feels like the biggest limitation or concern holding you back right now?',
          suggestedResponses: [
            'Financial cost & budget',
            'Family or support proximity',
            'Time & timeline pressure',
            'Uncertainty about the outcome',
          ],
        );

      case ConversationStage.decisionAnalysis:
        return const MockChatStep(
          nextStage: ConversationStage.exploringPossibilities,
          response:
              'I have enough context to separate the signal from the noise. Instead of forcing a binary yes-or-no, I have structured three distinct paths—including a balanced middle option.\n\nWould you like to examine these parallel futures or share one more constraint first?',
          suggestedResponses: [
            'Explore parallel futures',
            'Add one more constraint',
            'Compare the main trade-offs',
          ],
          readyForScenarios: true,
        );

      case ConversationStage.exploringPossibilities:
        return const MockChatStep(
          nextStage: ConversationStage.comparingFutures,
          response:
              'Each path carries distinct short-term friction and long-term upside. You can open the Future Exploration map anytime to inspect the branching tree, or move straight to comparing trade-offs.',
          suggestedResponses: [
            'Compare futures side by side',
            'Generate final decision report',
          ],
          readyForScenarios: true,
        );

      case ConversationStage.comparingFutures:
        return const MockChatStep(
          nextStage: ConversationStage.finalReport,
          response:
              'Your priorities and constraints point to clear trade-offs across all paths. Ready whenever you are to review your structured Final Decision Report.',
          suggestedResponses: [
            'Open final decision report',
          ],
          readyForScenarios: true,
        );

      case ConversationStage.finalReport:
        return const MockChatStep(
          nextStage: ConversationStage.finalReport,
          response:
              'Your session has reached a clear synthesis. Open the Final Decision Report below to save your decision, review next steps, or revisit any scenario.',
          suggestedResponses: [
            'Open final decision report',
          ],
          readyForScenarios: true,
        );
    }
  }

  static List<ScenarioPath> buildScenariosForPrompt(String topic) {
    final trimmed = topic.trim().isEmpty ? 'this decision' : topic.trim();
    return [
      ScenarioPath(
        id: 'path_custom_a',
        code: 'Path A',
        title: 'Commit to the bold move',
        subtitle: 'Pursue "$trimmed" wholeheartedly',
        description:
            'Take the primary leap forward, accepting short-term adjustment in exchange for higher upside and new momentum.',
        advantages: const [
          'Breaks inertia and unlocks new environments',
          'Strong alignment with long-term ambition',
          'Builds confidence through decisive action',
        ],
        disadvantages: const [
          'Higher upfront transition effort and uncertainty',
          'Requires restructuring parts of your current routine',
        ],
        risks: const [
          'Early adaptation friction if support systems are thin',
          'Resource strain if unexpected costs appear',
        ],
        shortTermImplications:
            'Immediate focus on logistics, setting milestones, and navigating an unfamiliar first 90 days.',
        longTermPossibilities:
            'Compounding growth, broader connections, and zero regret about not trying.',
        financialConsiderations:
            'Requires dedicated transition buffer for the first 3–6 months.',
        careerImplications:
            'Signals initiative and opens doors outside your current baseline.',
        personalConsiderations:
            'Stretches comfort zones and accelerates self-trust.',
        branchNodes: const [
          'Lock key logistics',
          'Navigate 90-day transition',
          'Build new baseline momentum',
        ],
      ),
      ScenarioPath(
        id: 'path_custom_b',
        code: 'Path B',
        title: 'Protect your current base',
        subtitle: 'Stay steady and optimize where you are',
        description:
            'Preserve your current stability, keeping financial and personal commitments predictable while strengthening your foundation.',
        advantages: const [
          'Predictable costs and low transition stress',
          'Preserves close relationships and existing routines',
          'Frees mental energy for steady execution',
        ],
        disadvantages: const [
          'Slower change of scenery or network expansion',
          'Risk of lingering "what if" curiosity',
        ],
        risks: const [
          'Stagnation if current environment lacks fresh challenges',
        ],
        shortTermImplications:
            'Minimal disruption; immediate focus stays on execution and saving resources.',
        longTermPossibilities:
            'Stronger reserves and readiness when an even better opportunity arrives.',
        financialConsiderations:
            'Preserves savings and avoids transition overhead.',
        careerImplications:
            'Steady progression within familiar expectations.',
        personalConsiderations:
            'High day-to-day predictability and calm.',
        branchNodes: const [
          'Refine current routine',
          'Reinvest saved resources',
          'Reassess in 6 months',
        ],
      ),
      ScenarioPath(
        id: 'path_custom_c',
        code: 'Path C',
        title: 'Run a low-risk experiment',
        subtitle: 'Test a reversible middle option first',
        description:
            'Design a 4–8 week trial, part-time commitment, or conditional milestone before making an irreversible call.',
        advantages: const [
          'Converts guesswork into firsthand evidence',
          'Keeps both primary options open longer',
          'Dramatically lowers downside exposure',
        ],
        disadvantages: const [
          'Requires extra coordination and clear decision deadlines',
          'Partial commitment may feel less decisive short term',
        ],
        risks: const [
          'Indecision if you never set a firm evaluation date',
        ],
        shortTermImplications:
            'Execute a time-boxed test with clear criteria for moving forward or stepping back.',
        longTermPossibilities:
            'An evidence-backed final choice with far lower anxiety.',
        financialConsiderations:
            'Caps financial exposure to a small, defined trial budget.',
        careerImplications:
            'Demonstrates thoughtful judgment while expanding real options.',
        personalConsiderations:
            'Reduces overwhelm by breaking one big choice into testable steps.',
        branchNodes: const [
          'Define 6-week experiment',
          'Evaluate real feedback',
          'Commit to best-fit path',
        ],
      ),
    ];
  }

  static DecisionReport buildReportForSession({
    required String title,
    required List<ScenarioPath> scenarios,
  }) {
    final first = scenarios.isNotEmpty ? scenarios.first : null;
    return DecisionReport(
      decisionSummary:
          'Structured exploration of "$title", balancing growth priorities, practical constraints, and reversible next steps.',
      optionsExplored: scenarios
          .map((s) => '${s.code} — ${s.title}: ${s.subtitle}')
          .toList(),
      comparisonSummary:
          'Committing boldly maximizes momentum and new environments at higher upfront effort; staying steady safeguards current stability; testing a middle option trades speed for evidence.',
      bestFitPathTitle:
          first != null ? '${first.code} — ${first.title}' : 'Path C — Run a low-risk experiment',
      bestFitRationale:
          'Aligned with the priorities and constraints surfaced during your conversation, moving forward intentionally—paired with clear guardrails—offers the clearest route to long-term clarity.',
      keyRisks: const [
        'Underestimating transition time or hidden recurring costs.',
        'Making a final call before verifying key assumptions with people already on that path.',
      ],
      nextSteps: const [
        'List the top two assumptions that must hold true over the next 90 days.',
        'Talk to someone who recently navigated a similar choice for grounded perspective.',
        'Set a calendar checkpoint to review your decision after completing step one.',
      ],
    );
  }
}
