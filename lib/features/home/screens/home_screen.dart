import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/parallel_button.dart';
import '../../../core/widgets/parallel_card.dart';
import '../../../core/widgets/parallel_logo.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/repositories/decision_repository.dart';
import '../../chat/screens/decision_chat_screen.dart';
import '../widgets/parallel_hero_visual.dart';
import '../widgets/recent_decision_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openNewDecision(BuildContext context, {String? initialPrompt}) {
    final controller = ParallelControllerScope.of(context);
    final session = controller.createNewSession(initialPrompt: initialPrompt);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DecisionChatScreen(sessionId: session.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ParallelControllerScope.of(context);
    final user = controller.currentUser;
    final recent = controller.recentSessions;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    const ParallelWordmark(),
                    const Spacer(),
                    InkWell(
                      onTap: () => controller.setTabIndex(3),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.cardBackground,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Center(
                          child: user != null
                              ? Text(
                                  user.avatarInitials,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryAccent,
                                  ),
                                )
                              : const Icon(
                                  Icons.person_outline_rounded,
                                  size: 20,
                                  color: AppColors.secondaryText,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Hey, ready to figure something out?',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                ),
                const SizedBox(height: 20),

                // Main Hero Card with Decision CTA
                ParallelCard(
                  highlighted: true,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your future, in parallel.',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Every decision creates a different possibility. Let's explore yours.",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.secondaryText,
                            ),
                      ),
                      const SizedBox(height: 16),
                      const ParallelHeroVisual(),
                      const SizedBox(height: 18),
                      ParallelButton(
                        label: "Let's Make a Decision",
                        icon: Icons.call_split_rounded,
                        fullWidth: true,
                        onPressed: () => _openNewDecision(context),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Tell Parallel what's on your mind. Explore possibilities and find clarity.",
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Recent Activity
                SectionHeader(
                  title: 'Recent decisions',
                  subtitle: 'Pick up where you left off or revisit outcomes',
                  actionLabel: recent.isNotEmpty ? 'View all' : null,
                  onActionTap: recent.isNotEmpty
                      ? () => controller.setTabIndex(2)
                      : null,
                ),
                const SizedBox(height: 14),
                if (recent.isEmpty)
                  EmptyStateView(
                    icon: Icons.explore_outlined,
                    title: 'No decisions explored yet',
                    description:
                        'Start your first structured conversation to map alternative futures and compare paths.',
                    actionLabel: 'Explore your first decision',
                    onAction: () => _openNewDecision(context),
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < recent.length; i++) ...[
                        RecentDecisionCard(
                          session: recent[i],
                          onTap: () {
                            controller.incrementRevisited(recent[i].id);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    DecisionChatScreen(sessionId: recent[i].id),
                              ),
                            );
                          },
                        ),
                        if (i < recent.length - 1) const SizedBox(height: 12),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
