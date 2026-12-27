import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

enum ParallelButtonVariant {
  primary,
  secondary,
  ghost,
  danger,
}

class ParallelButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ParallelButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final EdgeInsetsGeometry? padding;

  const ParallelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ParallelButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
    this.padding,
  });

  @override
  State<ParallelButton> createState() => _ParallelButtonState();
}

class _ParallelButtonState extends State<ParallelButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    BoxDecoration decoration;
    Color textColor;

    switch (widget.variant) {
      case ParallelButtonVariant.primary:
        decoration = BoxDecoration(
          gradient: isDisabled ? null : AppColors.primaryGradient,
          color: isDisabled ? AppColors.elevatedSurface : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: AppColors.primaryAccent.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
        );
        textColor = Colors.white;
        break;
      case ParallelButtonVariant.secondary:
        decoration = BoxDecoration(
          color: AppColors.elevatedSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.borderSubtle),
        );
        textColor = AppColors.primaryText;
        break;
      case ParallelButtonVariant.ghost:
        decoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        );
        textColor = AppColors.secondaryText;
        break;
      case ParallelButtonVariant.danger:
        decoration = BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
        );
        textColor = AppColors.danger;
        break;
    }

    return AnimatedScale(
      scale: _pressed && !isDisabled ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : widget.onPressed,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Ink(
            width: widget.fullWidth ? double.infinity : null,
            decoration: decoration,
            padding: widget.padding ??
                const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              mainAxisSize:
                  widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading) ...[
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: textColor),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDisabled ? AppColors.mutedText : textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
