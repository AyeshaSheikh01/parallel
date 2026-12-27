import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/parallel_button.dart';
import '../../../core/widgets/parallel_card.dart';
import '../../../data/repositories/decision_repository.dart';
import '../../../models/scenario_path.dart';
import 'final_decision_report_screen.dart';

class ScenarioComparisonScreen extends StatefulWidget {
  final String sessionId;

  const ScenarioComparisonScreen({
    super.key,
    required this.sessionId,
  });

  @override
  State<ScenarioComparisonScreen> createState() =>
      _ScenarioComparisonScreenState();
}

class _ScenarioComparisonScreenState extends State<ScenarioComparisonScreen> {
  int _selectedDimensionIndex = 0;

  static const List<String> _dimensions = [
    'Overview',
    'Financial',
    'Career',
    'Personal',
    'Risks',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = ParallelControllerScope.of(context);
    final session = controller.getSessionById(widget.sessionId);

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Scenario Comparison')),
        body: const Center(child: Text('Decision session not found.')),
      );
    }

    final scenarios = session.scenarios;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Compare Futures'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: List.generate(_dimensions.length, (i) {
                  final active = _selectedDimensionIndex == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_dimensions[i]),
                      selected: active,
                      selectedColor: AppColors.primaryAccent,
                      backgroundColor: AppColors.cardBackground,
                      side: BorderSide(
                        color: active
                            ? AppColors.primaryAccent
                            : AppColors.borderSubtle,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : AppColors.secondaryText,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedDimensionIndex = i);
                      },
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Qualitative comparison across key life dimensions—no arbitrary scores or guesses.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 16),
                        for (var i = 0; i < scenarios.length; i++) ...[
                          _ComparisonPathCard(
                            scenario: scenarios[i],
                            dimensionIndex: _selectedDimensionIndex,
                          ),
                          if (i < scenarios.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.secondaryBackground,
                border: Border(top: BorderSide(color: AppColors.borderSubtle)),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ParallelButton(
                    label: 'View Final Decision Report',
                    icon: Icons.task_alt_rounded,
                    fullWidth: true,
                    onPressed: () {
                      controller.ensureReportGenerated(widget.sessionId);
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FinalDecisionReportScreen(
                            sessionId: widget.sessionId,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonPathCard extends StatelessWidget {
  final ScenarioPath scenario;
  final int dimensionIndex;

  const _ComparisonPathCard({
    required this.scenario,
    required this.dimensionIndex,
  });

  @override
  Widget build(BuildContext context) {
    return ParallelCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                scenario.code,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Text('·', style: TextStyle(color: AppColors.mutedText)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  scenario.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (dimensionIndex == 0) ...[
            _CompareDetailBlock(
              label: 'Key benefits',
              text: scenario.advantages.join(' • '),
              accent: AppColors.success,
            ),
            const SizedBox(height: 10),
            _CompareDetailBlock(
              label: 'Trade-offs & drawbacks',
              text: scenario.disadvantages.join(' • '),
              accent: AppColors.warning,
            ),
          ] else if (dimensionIndex == 1)
            _CompareDetailBlock(
              label: 'Financial considerations',
              text: scenario.financialConsiderations,
              accent: AppColors.secondaryAccent,
            )
          else if (dimensionIndex == 2)
            _CompareDetailBlock(
              label: 'Career implications',
              text: scenario.careerImplications,
              accent: AppColors.primaryAccent,
            )
          else if (dimensionIndex == 3)
            _CompareDetailBlock(
              label: 'Personal considerations',
              text: scenario.personalConsiderations,
              accent: AppColors.secondaryAccent,
            )
          else
            _CompareDetailBlock(
              label: 'Risks & uncertainties',
              text: scenario.risks.join(' • '),
              accent: AppColors.danger,
            ),
        ],
      ),
    );
  }
}

class _CompareDetailBlock extends StatelessWidget {
  final String label;
  final String text;
  final Color accent;

  const _CompareDetailBlock({
    required this.label,
    required this.text,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
