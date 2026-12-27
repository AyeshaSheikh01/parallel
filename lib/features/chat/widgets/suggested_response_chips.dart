import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class SuggestedResponseChips extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onSelected;
  final bool enabled;

  const SuggestedResponseChips({
    super.key,
    required this.suggestions,
    required this.onSelected,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: suggestions.map((label) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryText,
                  ),
                ),
                backgroundColor: AppColors.elevatedSurface,
                side: const BorderSide(color: AppColors.borderAccent),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onPressed: enabled ? () => onSelected(label) : null,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
