import 'dart:math' as math;
import 'package:flutter/material.dart';

class VehicleRadarIllustration extends StatelessWidget {
  const VehicleRadarIllustration({
    super.key,
    required this.accentColor,
    required this.activeArcs,
  });

  final Color accentColor;
  final int activeArcs; // 0..3 sonar arcs

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 76,
      child: CustomPaint(
        painter: _VehicleRadarPainter(
          accentColor: accentColor,
          activeArcs: activeArcs.clamp(0, 3),
        ),
      ),
    );
  }
}

class _VehicleRadarPainter extends CustomPainter {
  _VehicleRadarPainter({
    required this.accentColor,
    required this.activeArcs,
  });

  final Color accentColor;
  final int activeArcs;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Simplified rear-view vehicle silhouette
    final bodyPaint = Paint()
      ..color = const Color(0xFFD5E4EE)
      ..style = PaintingStyle.fill;
    final roofPaint = Paint()
      ..color = const Color(0xFF8FA7B8)
      ..style = PaintingStyle.fill;
    final glassPaint = Paint()
      ..color = const Color(0xFF102A3C)
      ..style = PaintingStyle.fill;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, 25), width: 46, height: 20),
      const Radius.circular(6),
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    final roofRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, 15), width: 32, height: 12),
      const Radius.circular(4),
    );
    canvas.drawRRect(roofRect, roofPaint);

    final windowRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, 15), width: 26, height: 7),
      const Radius.circular(2),
    );
    canvas.drawRRect(windowRect, glassPaint);

    // Tail lights
    final tailPaint = Paint()..color = const Color(0xFFF04452);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 20, 21, 7, 4),
        const Radius.circular(1.5),
      ),
      tailPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 13, 21, 7, 4),
        const Radius.circular(1.5),
      ),
      tailPaint,
    );

    // Wheels
    final wheelPaint = Paint()..color = const Color(0xFF0A1722);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 20, 33, 8, 5),
        const Radius.circular(2),
      ),
      wheelPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 12, 33, 8, 5),
        const Radius.circular(2),
      ),
      wheelPaint,
    );

    // Sonar waves below vehicle
    for (int i = 1; i <= 3; i++) {
      final isActive = i <= activeArcs;
      final wavePaint = Paint()
        ..color = isActive ? accentColor : accentColor.withAlpha(45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;

      final radius = 10.0 + (i * 8.0);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, 38), radius: radius),
        math.pi * 0.22,
        math.pi * 0.56,
        false,
        wavePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VehicleRadarPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor ||
        oldDelegate.activeArcs != activeArcs;
  }
}
