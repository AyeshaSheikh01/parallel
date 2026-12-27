import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/scenario_path.dart';

class BranchingDecisionTree extends StatefulWidget {
  final String rootTitle;
  final List<ScenarioPath> scenarios;
  final String? selectedScenarioId;
  final ValueChanged<ScenarioPath> onSelectScenario;

  const BranchingDecisionTree({
    super.key,
    required this.rootTitle,
    required this.scenarios,
    required this.selectedScenarioId,
    required this.onSelectScenario,
  });

  @override
  State<BranchingDecisionTree> createState() => _BranchingDecisionTreeState();
}

class _BranchingDecisionTreeState extends State<BranchingDecisionTree>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex = widget.scenarios
        .indexWhere((s) => s.id == widget.selectedScenarioId);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_tree_rounded,
                size: 18,
                color: AppColors.primaryAccent,
              ),
              const SizedBox(width: 8),
              const Text(
                'Branching Possibility Map',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.scenarios.length} paths',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 150,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _TreeCanvasPainter(
                    count: widget.scenarios.length,
                    selectedIndex: activeIndex,
                    progress: Curves.easeOutCubic.transform(_controller.value),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.scenarios.map((scenario) {
              final isSelected = scenario.id == widget.selectedScenarioId;
              return InkWell(
                onTap: () => widget.onSelectScenario(scenario),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryAccent.withValues(alpha: 0.2)
                        : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryAccent
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Text(
                    '${scenario.code}: ${scenario.title}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primaryText
                          : AppColors.secondaryText,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          const Text(
            'Hypothetical scenarios illustrate possible trade-offs, not guaranteed predictions.',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _TreeCanvasPainter extends CustomPainter {
  final int count;
  final int selectedIndex;
  final double progress;

  _TreeCanvasPainter({
    required this.count,
    required this.selectedIndex,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final safeCount = count < 1 ? 1 : count;
    final origin = Offset(22, size.height * 0.5);
    final midX = size.width * 0.45;
    final endX = size.width - 26;

    // Origin pulse
    canvas.drawCircle(
      origin,
      11,
      Paint()..color = AppColors.primaryAccent.withValues(alpha: 0.18),
    );
    canvas.drawCircle(origin, 5, Paint()..color = Colors.white);

    for (var i = 0; i < safeCount; i++) {
      final ratio = safeCount == 1 ? 0.5 : i / (safeCount - 1);
      final targetY = 20 + ratio * (size.height - 40);
      final target = Offset(endX, targetY);
      final isSelected = i == selectedIndex;

      final color = isSelected
          ? AppColors.primaryAccent
          : (i % 2 == 0
              ? AppColors.secondaryAccent
              : const Color(0xFF8E8AA8));

      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..cubicTo(
          origin.dx + (midX - origin.dx) * progress,
          origin.dy,
          midX,
          target.dy,
          origin.dx + (target.dx - origin.dx) * progress,
          origin.dy + (target.dy - origin.dy) * progress,
        );

      final paint = Paint()
        ..color = color.withValues(alpha: isSelected ? 1.0 : 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 2.8 : 1.7
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(path, paint);

      if (progress > 0.75) {
        final nodeOpacity = ((progress - 0.75) * 4).clamp(0.0, 1.0);
        // Intermediate milestone node
        final midPoint = Offset(size.width * 0.58, target.dy);
        canvas.drawCircle(
          midPoint,
          3.5,
          Paint()..color = color.withValues(alpha: 0.75 * nodeOpacity),
        );

        // Terminal path node
        canvas.drawCircle(
          target,
          isSelected ? 7.5 : 5.5,
          Paint()..color = color.withValues(alpha: nodeOpacity),
        );
        if (isSelected) {
          canvas.drawCircle(
            target,
            3,
            Paint()..color = Colors.white.withValues(alpha: nodeOpacity),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TreeCanvasPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.count != count;
  }
}
