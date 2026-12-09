import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Shared rounded surface card matching the 16 dp radius and hairline border.
class YummyCard extends StatelessWidget {
  const YummyCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final box = Container(
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? c.border.withValues(alpha: 0.7)),
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: box,
      ),
    );
  }
}

/// Vector illustration of Egyptian Ful & Baladi bread matching the design art.
class FulBowlIllustration extends StatelessWidget {
  const FulBowlIllustration({
    super.key,
    this.size = 56,
    this.circular = false,
  });

  final double size;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final painter = CustomPaint(
      size: Size.square(size),
      painter: _FulBowlPainter(
        outline: const Color(0xFF2B3530),
        rimColor: const Color(0xFFF6F2EA),
        bowlFill: const Color(0xFFEDE4D3),
      ),
    );
    if (circular) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.surfaceMuted,
          border: Border.all(color: c.border),
        ),
        padding: EdgeInsets.all(size * 0.08),
        child: painter,
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border.withValues(alpha: 0.5)),
      ),
      padding: EdgeInsets.all(size * 0.09),
      child: painter,
    );
  }
}

class _FulBowlPainter extends CustomPainter {
  const _FulBowlPainter({
    required this.outline,
    required this.rimColor,
    required this.bowlFill,
  });

  final Color outline;
  final Color rimColor;
  final Color bowlFill;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s * 0.46, s * 0.48);
    final outerR = s * 0.39;
    final innerR = s * 0.32;

    final stroke = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, s * 0.025)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Plate rim + bowl interior
    canvas.drawCircle(center, outerR, Paint()..color = rimColor);
    canvas.drawCircle(center, outerR, stroke);
    canvas.drawCircle(center, innerR, Paint()..color = bowlFill);
    canvas.drawCircle(center, innerR, stroke);

    // Golden fava beans
    final beanPaint = Paint()..color = const Color(0xFFE5A524);
    final beanPositions = [
      Offset(-0.14, -0.14),
      Offset(0.0, -0.16),
      Offset(0.13, -0.10),
      Offset(-0.18, 0.0),
      Offset(-0.04, -0.02),
      Offset(0.10, 0.02),
      Offset(-0.12, 0.14),
      Offset(0.02, 0.15),
      Offset(0.14, 0.14),
    ];
    for (final p in beanPositions) {
      final pos = center + Offset(p.dx * s, p.dy * s);
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: s * 0.11, height: s * 0.08),
        beanPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: s * 0.11, height: s * 0.08),
        stroke..strokeWidth = math.max(0.8, s * 0.016),
      );
    }

    // Tomato & lemon wedges inside bowl
    final tomatoPaint = Paint()..color = const Color(0xFFE36B44);
    canvas.drawArc(
      Rect.fromCircle(
        center: center + Offset(s * 0.14, -s * 0.11),
        radius: s * 0.11,
      ),
      -0.3,
      2.2,
      true,
      tomatoPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: center + Offset(-s * 0.15, s * 0.11),
        radius: s * 0.10,
      ),
      1.8,
      2.1,
      true,
      tomatoPaint,
    );

    // Fresh parsley leaves
    final herbPaint = Paint()..color = const Color(0xFF1F9D6B);
    canvas.drawCircle(center + Offset(-s * 0.02, -s * 0.05), s * 0.05, herbPaint);
    canvas.drawCircle(center + Offset(s * 0.04, -s * 0.02), s * 0.04, herbPaint);

    // Baladi bread wedge tucked at bottom-right
    final breadPath = Path()
      ..moveTo(s * 0.56, s * 0.86)
      ..quadraticBezierTo(s * 0.90, s * 0.85, s * 0.94, s * 0.56)
      ..lineTo(s * 0.68, s * 0.68)
      ..close();
    canvas.drawPath(breadPath, Paint()..color = const Color(0xFFE6C875));
    canvas.drawPath(
      breadPath,
      stroke..strokeWidth = math.max(1.0, s * 0.022),
    );
  }

  @override
  bool shouldRepaint(covariant _FulBowlPainter oldDelegate) => false;
}
