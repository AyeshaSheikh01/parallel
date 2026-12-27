import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/parallel_button.dart';
import '../../../data/repositories/decision_repository.dart';
import '../widgets/branching_tree_painter.dart';
import '../widgets/expandable_scenario_card.dart';
import 'final_decision_report_screen.dart';
import 'scenario_comparison_screen.dart';

class FutureExplorationScreen extends StatefulWidget {
  final String sessionId;

  const FutureExplorationScreen({
    super.key,
    required this.sessionId,
  });

  @override
  State<FutureExplorationScreen> createState() =>
      _FutureExplorationScreenState();
}

class _FutureExplorationScreenState extends State<FutureExplorationScreen> {
  String? _expandedScenarioId;

  @override
  Widget build(BuildContext context) {
    final controller = ParallelControllerScope.of(context);
    final session = controller.getSessionById(widget.sessionId);

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Future Exploration')),
        body: const Center(child: Text('Decision session not found.')),
      );
    }

    final scenarios = session.scenarios;
    final activeId = _expandedScenarioId ??
        (scenarios.isNotEmpty ? scenarios.first.id : null);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Future Exploration'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ScenarioComparisonScreen(sessionId: widget.sessionId),
                ),
              );
            },
            child: const Text('Compare'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap any path below to expand its trade-offs, short-term friction, and long-term possibilities.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 18),
                        BranchingDecisionTree(
                          rootTitle: session.title,
                          scenarios: scenarios,
                          selectedScenarioId: activeId,
                          onSelectScenario: (scenario) {
                            setState(() {
                              _expandedScenarioId = scenario.id;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        for (var i = 0; i < scenarios.length; i++) ...[
                          ExpandableScenarioCard(
                            scenario: scenarios[i],
                            isExpanded: scenarios[i].id == activeId,
                            onToggle: () {
                              setState(() {
                                _expandedScenarioId =
                                    scenarios[i].id == activeId
                                        ? null
                                        : scenarios[i].id;
                              });
                            },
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
                  child: Row(
                    children: [
                      Expanded(
                        child: ParallelButton(
                          label: 'Compare Paths',
                          variant: ParallelButtonVariant.secondary,
                          icon: Icons.compare_arrows_rounded,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ScenarioComparisonScreen(
                                  sessionId: widget.sessionId,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ParallelButton(
                          label: 'Final Report',
                          icon: Icons.description_outlined,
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
                    ],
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
