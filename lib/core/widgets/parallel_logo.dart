import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ParallelLogoMark extends StatelessWidget {
  final double size;

  const ParallelLogoMark({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ParallelGlyphPainter(),
    );
  }
}

class _ParallelGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final trunkPaint = Paint()
      ..shader = AppColors.primaryGradient.createShader(
        Rect.fromLTWH(0, 0, w, h),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round;

    final secondaryPaint = Paint()
      ..color = AppColors.secondaryAccent.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round;

    // Central origin stem branching into parallel timelines
    final leftBranch = Path()
      ..moveTo(w * 0.28, h * 0.85)
      ..cubicTo(w * 0.28, h * 0.45, w * 0.28, h * 0.35, w * 0.28, h * 0.16);
    canvas.drawPath(leftBranch, trunkPaint);

    final rightBranch = Path()
      ..moveTo(w * 0.28, h * 0.62)
      ..cubicTo(w * 0.56, h * 0.58, w * 0.72, h * 0.44, w * 0.72, h * 0.16);
    canvas.drawPath(rightBranch, secondaryPaint);

    final dotPaint = Paint()..color = AppColors.primaryText;
    canvas.drawCircle(Offset(w * 0.28, h * 0.16), w * 0.07, dotPaint);
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.16),
      w * 0.065,
      Paint()..color = AppColors.secondaryAccent,
    );
    canvas.drawCircle(
      Offset(w * 0.28, h * 0.85),
      w * 0.06,
      Paint()..color = AppColors.primaryAccent,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ParallelWordmark extends StatelessWidget {
  final double markSize;
  final double fontSize;

  const ParallelWordmark({
    super.key,
    this.markSize = 26,
    this.fontSize = 19,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ParallelLogoMark(size: markSize),
        const SizedBox(width: 10),
        Text(
          'Parallel',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.primaryText,
          ),
        ),
      ],
    );
  }
}
