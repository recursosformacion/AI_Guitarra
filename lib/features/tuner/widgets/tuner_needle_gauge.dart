import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/theme.dart';

class TunerNeedleGauge extends StatelessWidget {
  final double centDeviation; // -50 to +50
  final bool isInTune;

  const TunerNeedleGauge({
    super.key,
    required this.centDeviation,
    required this.isInTune,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: CustomPaint(
        painter: _TunerGaugePainter(
          centDeviation: centDeviation,
          isInTune: isInTune,
        ),
      ),
    );
  }
}

class _TunerGaugePainter extends CustomPainter {
  final double centDeviation;
  final bool isInTune;

  _TunerGaugePainter({
    required this.centDeviation,
    required this.isInTune,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 20);
    final radius = min(size.width / 2 - 20, size.height - 40);

    final Paint arcPaint = Paint()
      ..color = ObsidianTheme.outlineVariant.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final Paint centerDotPaint = Paint()
      ..color = isInTune ? ObsidianTheme.success : ObsidianTheme.primary
      ..style = PaintingStyle.fill;

    final Paint needlePaint = Paint()
      ..color = isInTune ? ObsidianTheme.success : ObsidianTheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Draw the base gauge arc (from -135 to -45 degrees)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -135 * pi / 180,
      90 * pi / 180,
      false,
      arcPaint,
    );

    // Draw scale ticks
    const int tickCount = 11; // -50, -40, -30, -20, -10, 0, 10, 20, 30, 40, 50
    for (int i = 0; i < tickCount; i++) {
      final double cents = -50.0 + (i * 10);
      final double angle = (-90 + (cents / 50.0) * 45.0) * pi / 180;
      
      final bool isCenter = i == 5;
      final double tickLength = isCenter ? 16.0 : 8.0;
      
      final Offset startPoint = Offset(
        center.dx + (radius - 2) * cos(angle),
        center.dy + (radius - 2) * sin(angle),
      );
      final Offset endPoint = Offset(
        center.dx + (radius - 2 - tickLength) * cos(angle),
        center.dy + (radius - 2 - tickLength) * sin(angle),
      );

      final Paint tickPaint = Paint()
        ..color = isCenter
            ? (isInTune ? ObsidianTheme.success : ObsidianTheme.outline)
            : ObsidianTheme.outline.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCenter ? 2.5 : 1.0;

      canvas.drawLine(startPoint, endPoint, tickPaint);
    }

    // Draw center point base
    canvas.drawCircle(center, 8.0, centerDotPaint);
    canvas.drawCircle(
      center,
      14.0,
      Paint()
        ..color = (isInTune ? ObsidianTheme.success : ObsidianTheme.primary).withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Draw the needle pointing to the cent deviation
    final double needleAngle = (-90 + (centDeviation / 50.0) * 45.0) * pi / 180;
    final Offset needleEnd = Offset(
      center.dx + (radius - 12) * cos(needleAngle),
      center.dy + (radius - 12) * sin(needleAngle),
    );

    // Glow effect for the needle
    final Path needleGlowPath = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(needleEnd.dx, needleEnd.dy);
    
    canvas.drawPath(
      needleGlowPath,
      Paint()
        ..color = (isInTune ? ObsidianTheme.success : ObsidianTheme.primary).withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0),
    );

    canvas.drawLine(center, needleEnd, needlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
