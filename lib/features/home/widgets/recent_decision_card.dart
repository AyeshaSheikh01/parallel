import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/parallel_card.dart';
import '../../../models/decision_enums.dart';
import '../../../models/decision_session.dart';

class RecentDecisionCard extends StatelessWidget {
  final DecisionSession session;
  final VoidCallback onTap;

  const RecentDecisionCard({
    super.key,
    required this.session,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = session.status == DecisionStatus.completed;

    return ParallelCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: (isCompleted
                      ? AppColors.primaryAccent
                      : AppColors.secondaryAccent)
                  .withValues(alpha: 0.14),
              border: Border.all(
                color: (isCompleted
                        ? AppColors.primaryAccent
                        : AppColors.secondaryAccent)
                    .withValues(alpha: 0.28),
              ),
            ),
            child: Icon(
              isCompleted
                  ? Icons.alt_route_rounded
                  : Icons.chat_bubble_outline_rounded,
              size: 20,
              color: isCompleted
                  ? AppColors.primaryAccent
                  : AppColors.secondaryAccent,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${session.category.label} · ${session.scenariosCount} paths · ${DateFormatter.formatRelative(session.updatedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isCompleted ? 'Completed' : 'In Progress',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isCompleted
                      ? AppColors.success
                      : AppColors.secondaryAccent,
                ),
              ),
              const SizedBox(height: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.mutedText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
