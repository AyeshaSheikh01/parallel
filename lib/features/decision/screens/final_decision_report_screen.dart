import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/loading_state_view.dart';
import '../../../core/widgets/parallel_button.dart';
import '../../../core/widgets/parallel_card.dart';
import '../../../data/mock_data/mock_chat_flows.dart';
import '../../../data/repositories/decision_repository.dart';
import 'future_exploration_screen.dart';

class FinalDecisionReportScreen extends StatelessWidget {
  final String sessionId;

  const FinalDecisionReportScreen({
    super.key,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = ParallelControllerScope.of(context);
    final session = controller.getSessionById(sessionId);

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Decision Report')),
        body: const Center(child: Text('Decision session not found.')),
      );
    }

    final report = session.report ??
        (controller.isUsingMockBackend
            ? MockChatFlows.buildReportForSession(
                title: session.title,
                scenarios: session.scenarios,
              )
            : null);

    if (report == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Decision Report')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: controller.isLoading
                ? const LoadingStateView(
                    message: 'Synthesizing your Final Decision Report...',
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        controller.errorMessage ??
                            'Unable to generate your decision report yet.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      ParallelButton(
                        label: 'Retry Report',
                        onPressed: () =>
                            controller.ensureReportGenerated(sessionId),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Decision Report'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FutureExplorationScreen(sessionId: sessionId),
                ),
              );
            },
            child: const Text('Scenarios'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ParallelCard(
                    highlighted: true,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.success.withValues(alpha: 0.16),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your possibilities have been explored. Your decision report is ready.',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                session.title,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  _ReportSectionCard(
                    title: 'Decision summary',
                    body: report.decisionSummary,
                  ),
                  const SizedBox(height: 12),

                  _ReportBulletCard(
                    title: 'Options explored',
                    items: report.optionsExplored,
                    bulletColor: AppColors.secondaryAccent,
                  ),
                  const SizedBox(height: 12),

                  _ReportSectionCard(
                    title: 'Comparison & trade-offs',
                    body: report.comparisonSummary,
                  ),
                  const SizedBox(height: 12),

                  ParallelCard(
                    highlighted: true,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Best-fit option',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryAccent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          report.bestFitPathTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          report.bestFitRationale,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  _ReportBulletCard(
                    title: 'Risks & uncertainties',
                    items: report.keyRisks,
                    bulletColor: AppColors.warning,
                  ),
                  const SizedBox(height: 12),

                  _ReportBulletCard(
                    title: 'Recommended next steps',
                    items: report.nextSteps,
                    bulletColor: AppColors.success,
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: ParallelButton(
                          label: session.isSaved
                              ? 'Saved to History'
                              : 'Save Decision',
                          variant: ParallelButtonVariant.secondary,
                          icon: session.isSaved
                              ? Icons.bookmark_added_rounded
                              : Icons.bookmark_border_rounded,
                          onPressed: () {
                            controller.markSessionSaved(sessionId);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Decision report saved to your History.',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ParallelButton(
                          label: 'Finish Session',
                          icon: Icons.done_all_rounded,
                          onPressed: () {
                            controller.markSessionCompleted(sessionId);
                            Navigator.of(context)
                                .popUntil((route) => route.isFirst);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FutureExplorationScreen(
                              sessionId: sessionId,
                            ),
                          ),
                        );
                      },
                      child: const Text('Revisit explored scenarios'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportSectionCard extends StatelessWidget {
  final String title;
  final String body;

  const _ReportSectionCard({
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return ParallelCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primaryText.withValues(alpha: 0.9),
                ),
          ),
        ],
      ),
    );
  }
}

class _ReportBulletCard extends StatelessWidget {
  final String title;
  final List<String> items;
  final Color bulletColor;

  const _ReportBulletCard({
    required this.title,
    required this.items,
    required this.bulletColor,
  });

  @override
  Widget build(BuildContext context) {
    return ParallelCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 7, right: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: bulletColor,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.primaryText.withValues(alpha: 0.9),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
