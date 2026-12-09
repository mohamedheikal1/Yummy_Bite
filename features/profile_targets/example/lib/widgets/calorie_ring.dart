import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Animated circular calorie ring matching the Today dashboard card.
class CalorieRing extends StatelessWidget {
  const CalorieRing({
    super.key,
    required this.remainingKcal,
    required this.targetKcal,
    required this.remainingLabel,
    this.size = 132,
  });

  final int remainingKcal;
  final int targetKcal;
  final String remainingLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final consumed = (targetKcal - remainingKcal).clamp(0, targetKcal);
    final progress = targetKcal <= 0 ? 0.0 : consumed / targetKcal;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: value,
              trackColor: c.track,
              progressColor: c.primary,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$remainingKcal',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: c.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    remainingLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: c.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.5;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawOval(arcRect, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.progressColor != progressColor;
}

/// Data item for a single macro column (Protein, Carbs, Fat).
class MacroMetric {
  const MacroMetric({
    required this.label,
    required this.valueText,
    required this.color,
    this.progress,
  });

  final String label;
  final String valueText;
  final Color color;
  final double? progress;
}

/// 3-column macro summary bar used on Today and Meal Analysis screens.
class MacroColumnsRow extends StatelessWidget {
  const MacroColumnsRow({
    super.key,
    required this.metrics,
    this.barOnTop = false,
  });

  final List<MacroMetric> metrics;
  final bool barOnTop;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    return Row(
      children: [
        for (int i = 0; i < metrics.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (barOnTop) ...[
                  _MacroBar(
                    color: metrics[i].color,
                    track: c.track,
                    progress: metrics[i].progress ?? 1.0,
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  metrics[i].label,
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  metrics[i].valueText,
                  style: TextStyle(
                    fontSize: barOnTop ? 16 : 13,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (!barOnTop) ...[
                  const SizedBox(height: 8),
                  _MacroBar(
                    color: metrics[i].color,
                    track: c.track,
                    progress: metrics[i].progress ?? 0.6,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MacroBar extends StatelessWidget {
  const _MacroBar({
    required this.color,
    required this.track,
    required this.progress,
  });

  final Color color;
  final Color track;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 5,
        width: double.infinity,
        child: Stack(
          children: [
            Container(color: track),
            FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
