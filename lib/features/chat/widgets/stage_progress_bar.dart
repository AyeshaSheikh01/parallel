import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/decision_enums.dart';

class StageProgressBar extends StatelessWidget {
  final ConversationStage currentStage;

  const StageProgressBar({
    super.key,
    required this.currentStage,
  });

  @override
  Widget build(BuildContext context) {
    const stages = ConversationStage.values;
    final activeIndex = currentStage.stepIndex;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        border: Border(
          bottom: BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Stage ${activeIndex + 1} of ${stages.length}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '·',
                style: TextStyle(color: AppColors.mutedText),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  currentStage.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(stages.length, (i) {
              final isDone = i < activeIndex;
              final isCurrent = i == activeIndex;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  height: 4,
                  margin: EdgeInsets.only(right: i == stages.length - 1 ? 0 : 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: (isDone || isCurrent)
                        ? AppColors.primaryGradient
                        : null,
                    color: (isDone || isCurrent)
                        ? null
                        : AppColors.borderSubtle,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
