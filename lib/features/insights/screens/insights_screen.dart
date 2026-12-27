import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/parallel_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/repositories/decision_repository.dart';
import '../../../models/decision_enums.dart';
import '../../chat/screens/decision_chat_screen.dart';
import '../widgets/insights_charts.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ParallelControllerScope.of(context);
    final sessions = controller.sessions;
    final showEmpty = controller.showEmptyInsightsDemo || sessions.isEmpty;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Insights',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sample decision intelligence preview',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: controller.toggleInsightsEmptyDemo,
                      child: Text(
                        controller.showEmptyInsightsDemo
                            ? 'Show sample data'
                            : 'Preview empty state',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (showEmpty)
                  EmptyStateView(
                    icon: Icons.insights_outlined,
                    title: 'Your decision insights will appear here',
                    description:
                        'Explore your first decision and compare alternative paths to unlock category patterns and activity trends.',
                    actionLabel: "Let's Make a Decision",
                    onAction: () {
                      final session = controller.createNewSession();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              DecisionChatScreen(sessionId: session.id),
                        ),
                      );
                    },
                  )
                else ...[
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.55,
                    children: [
                      _MetricTile(
                        label: 'Decisions explored',
                        value: '${controller.totalDecisions}',
                        accent: AppColors.primaryAccent,
                      ),
                      _MetricTile(
                        label: 'Scenarios generated',
                        value: '${controller.totalScenariosGenerated}',
                        accent: AppColors.secondaryAccent,
                      ),
                      _MetricTile(
                        label: 'Completed decisions',
                        value: '${controller.completedDecisionsCount}',
                        accent: AppColors.success,
                      ),
                      _MetricTile(
                        label: 'Decisions revisited',
                        value: '${controller.revisitedDecisionsCount}',
                        accent: AppColors.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  ParallelCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Decision activity over time',
                          subtitle: 'Sample 6-week reflection cadence',
                        ),
                        const SizedBox(height: 16),
                        const WeeklyActivityChart(
                          weeklyCounts: [1, 2, 1, 3, 2, 4],
                          labels: ['W1', 'W2', 'W3', 'W4', 'W5', 'Now'],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  ParallelCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(
                          title: 'Most explored categories',
                          subtitle: 'Based on your current sessions',
                        ),
                        const SizedBox(height: 16),
                        ...controller.categoryBreakdown.entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CategoryDistributionBar(
                              label: entry.key.label,
                              count: entry.value,
                              total: controller.totalDecisions,
                              color: entry.key == DecisionCategory.education
                                  ? AppColors.primaryAccent
                                  : AppColors.secondaryAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  ParallelCard(
                    highlighted: true,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Your Decision Patterns',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ),
                            Text(
                              'Sample preview',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryAccent,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        _PatternRow(
                          title: 'Long-term autonomy over short-term comfort',
                          description:
                              'Sample sessions frequently weigh independent growth against immediate familiarity.',
                        ),
                        SizedBox(height: 10),
                        _PatternRow(
                          title: 'Preference for reversible experiments',
                          description:
                              'Staged middle options help reduce anxiety before making multi-year commitments.',
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return ParallelCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.secondaryText,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: accent,
              letterSpacing: -0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _PatternRow extends StatelessWidget {
  final String title;
  final String description;

  const _PatternRow({
    required this.title,
    required this.description,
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
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
