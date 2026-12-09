import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/ui_models.dart';
import '../theme/app_theme.dart';

/// Weight trend chart keeping the chronological axis left-to-right per guide.
class WeightTrendChart extends StatelessWidget {
  const WeightTrendChart({
    super.key,
    required this.points,
    required this.goalLabel,
  });

  final List<UiWeightPoint> points;
  final String goalLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final minVal = points.map((p) => p.kg).reduce(math.min);
    final maxVal = points.map((p) => p.kg).reduce(math.max);
    final lower = (math.min(70.0, minVal)).floorToDouble();
    final upper = (math.max(74.0, maxVal)).ceilToDouble();
    final mid = ((lower + upper) / 2);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 128,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _AxisText(upper.toStringAsFixed(0), c.textSecondary),
                      _AxisText(mid.toStringAsFixed(0), c.textSecondary),
                      _AxisText(lower.toStringAsFixed(0), c.textSecondary),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomPaint(
                    painter: _WeightLinePainter(
                      points: points,
                      minY: lower,
                      maxY: upper,
                      lineColor: c.primary,
                      gridColor: c.border,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 34, right: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                goalLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 34),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _AxisText(points.first.label, c.textSecondary),
                _AxisText(points[points.length ~/ 2].label, c.textSecondary),
                _AxisText(points.last.label, c.textSecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AxisText extends StatelessWidget {
  const _AxisText(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: 11, color: color));
}

class _WeightLinePainter extends CustomPainter {
  const _WeightLinePainter({
    required this.points,
    required this.minY,
    required this.maxY,
    required this.lineColor,
    required this.gridColor,
  });

  final List<UiWeightPoint> points;
  final double minY;
  final double maxY;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final factor in [0.05, 0.5, 0.95]) {
      final y = size.height * factor;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (points.length < 2) return;
    final range = math.max(1.0, maxY - minY);
    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final normY = (points[i].kg - minY) / range;
      final y = size.height * 0.95 - normY * (size.height * 0.9);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _WeightLinePainter old) =>
      old.points != points ||
      old.lineColor != lineColor ||
      old.gridColor != gridColor;
}
