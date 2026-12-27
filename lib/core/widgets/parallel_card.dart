import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';

class ParallelCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool highlighted;
  final Color? backgroundColor;

  const ParallelCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.highlighted = false,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: backgroundColor ?? AppColors.cardBackground,
      gradient: highlighted ? AppColors.cardGlowGradient : null,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      border: Border.all(
        color: highlighted ? AppColors.borderAccent : AppColors.borderSubtle,
        width: 1,
      ),
      boxShadow: highlighted
          ? [
              BoxShadow(
                color: AppColors.primaryAccent.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
    );

    final content = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      child: child,
    );

    return Container(
      margin: margin,
      decoration: decoration,
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: content,
              ),
            )
          : content,
    );
  }
}
