import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ParallelHeroVisual extends StatefulWidget {
  const ParallelHeroVisual({super.key});

  @override
  State<ParallelHeroVisual> createState() => _ParallelHeroVisualState();
}

class _ParallelHeroVisualState extends State<ParallelHeroVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 126,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _ParallelBranchesPainter(phase: _controller.value),
          );
        },
      ),
    );
  }
}

class _ParallelBranchesPainter extends CustomPainter {
  final double phase;

  _ParallelBranchesPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final origin = Offset(w * 0.08, h * 0.54);

    // Subtle background radial halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.primaryAccent.withValues(alpha: 0.16),
          AppColors.secondaryAccent.withValues(alpha: 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.58, h * 0.5), radius: w * 0.55));
    canvas.drawRect(Offset.zero & size, haloPaint);

    final gridPaint = Paint()
      ..color = AppColors.borderSubtle.withValues(alpha: 0.35)
      ..strokeWidth = 0.8;

    for (var i = 1; i <= 3; i++) {
      final y = h * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    final drift = math.sin(phase * math.pi) * 6.0;

    final branches = [
      (
        target: Offset(w * 0.90, h * 0.22 - drift),
        color: AppColors.primaryAccent,
        stroke: 2.6,
        label: 'Path A',
      ),
      (
        target: Offset(w * 0.92, h * 0.52),
        color: AppColors.secondaryAccent,
        stroke: 2.2,
        label: 'Path B',
      ),
      (
        target: Offset(w * 0.88, h * 0.82 + drift),
        color: const Color(0xFF9C8CFF).withValues(alpha: 0.72),
        stroke: 1.8,
        label: 'Path C',
      ),
    ];

    for (final branch in branches) {
      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..cubicTo(
          w * 0.36,
          origin.dy,
          w * 0.54,
          branch.target.dy,
          branch.target.dx,
          branch.target.dy,
        );

      final glowPaint = Paint()
        ..color = branch.color.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = branch.stroke + 5
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, glowPaint);

      final linePaint = Paint()
        ..color = branch.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = branch.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, linePaint);

      // End node
      canvas.drawCircle(
        branch.target,
        5.5,
        Paint()..color = branch.color,
      );
      canvas.drawCircle(
        branch.target,
        2.5,
        Paint()..color = Colors.white,
      );
    }

    // Origin node
    canvas.drawCircle(
      origin,
      8,
      Paint()..color = AppColors.primaryAccent.withValues(alpha: 0.3),
    );
    canvas.drawCircle(origin, 4.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _ParallelBranchesPainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}
