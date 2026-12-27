import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'parallel_button.dart';
import 'parallel_card.dart';

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return ParallelCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryAccent.withValues(alpha: 0.14),
              border: Border.all(
                color: AppColors.primaryAccent.withValues(alpha: 0.28),
              ),
            ),
            child: Icon(
              icon,
              size: 26,
              color: AppColors.primaryAccent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            ParallelButton(
              label: actionLabel!,
              onPressed: onAction,
              variant: ParallelButtonVariant.secondary,
            ),
          ],
        ],
      ),
    );
  }
}
