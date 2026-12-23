import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/parking_telemetry.dart';
import '../models/parking_zone.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_components.dart';
import '../theme/parksense_spacing.dart';
import '../theme/parksense_typography.dart';
import 'parking_zone_badge.dart';
import 'vehicle_radar_illustration.dart';

class ParkingDistanceGauge extends StatelessWidget {
  const ParkingDistanceGauge({
    super.key,
    required this.isConnected,
    required this.isStale,
    required this.telemetry,
    this.showZoneColors = true,
  });

  final bool isConnected;
  final bool isStale;
  final ParkingTelemetry? telemetry;
  final bool showZoneColors;

  @override
  Widget build(BuildContext context) {
    final t = telemetry;
    final hasLiveValid = isConnected &&
        !isStale &&
        t != null &&
        t.isValid &&
        t.distanceCm != null &&
        !t.isSensorError;

    final Color accentColor;
    final int activeArcs;
    final double targetProgress;

    if (!isConnected || t == null || isStale) {
      accentColor = ParkSenseColors.sensorError;
      activeArcs = 0;
      targetProgress = 0.0;
    } else if (!hasLiveValid) {
      accentColor = showZoneColors
          ? ParkSenseColors.forZone(t.zone)
          : ParkSenseColors.secondaryText;
      activeArcs = 0;
      targetProgress = 0.0;
    } else {
      accentColor = showZoneColors
          ? ParkSenseColors.forZone(t.zone)
          : ParkSenseColors.primary;
      // Map distance 0..100 cm to 1.0..0.15 arc fill (closer = fuller alert arc)
      final clamped = t.distanceCm!.clamp(0.0, 100.0);
      targetProgress = (1.0 - (clamped / 115.0)).clamp(0.15, 1.0);
      activeArcs = switch (t.zone) {
        ParkingZone.danger => 3,
        ParkingZone.warning => 3,
        ParkingZone.caution => 2,
        ParkingZone.safe => 1,
        ParkingZone.sensorError => 0,
      };
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isDanger = t?.zone == ParkingZone.danger;
    final animDuration = (reduceMotion || isDanger || !hasLiveValid)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return ParkSenseCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ParkSenseSpacing.lg,
        vertical: ParkSenseSpacing.xl,
      ),
      borderColor: hasLiveValid ? accentColor.withAlpha(110) : ParkSenseColors.border,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: targetProgress),
            duration: animDuration,
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) {
              return SizedBox(
                width: 256,
                height: 236,
                child: CustomPaint(
                  painter: _SegmentedGaugePainter(
                    progress: progress,
                    activeColor: accentColor,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        VehicleRadarIllustration(
                          accentColor: accentColor,
                          activeArcs: activeArcs,
                        ),
                        const SizedBox(height: 8),
                        _buildDistanceReadout(hasLiveValid, t),
                        const SizedBox(height: 10),
                        _buildStatePill(hasLiveValid, t),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: ParkSenseSpacing.md),
          Text(
            _contextualMessage(hasLiveValid, t),
            style: ParkSenseTypography.bodyMuted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDistanceReadout(bool hasLiveValid, ParkingTelemetry? t) {
    if (!isConnected) {
      return const Text(
        'Offline',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: ParkSenseColors.secondaryText,
        ),
      );
    }
    if (t == null) {
      return const Text(
        'Waiting...',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: ParkSenseColors.secondaryText,
        ),
      );
    }
    if (isStale) {
      return const Text(
        'Stale',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: ParkSenseColors.sensorError,
        ),
      );
    }
    if (!hasLiveValid) {
      return Text(
        t.isSensorError ? 'Sensor Error' : 'Unavailable',
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: ParkSenseColors.sensorError,
        ),
      );
    }

    return Semantics(
      label: 'Distance ${t.distanceCm!.toStringAsFixed(1)} centimetres',
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: t.distanceCm!.toStringAsFixed(1),
              style: ParkSenseTypography.distanceValue,
            ),
            const TextSpan(
              text: ' cm',
              style: ParkSenseTypography.distanceUnit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatePill(bool hasLiveValid, ParkingTelemetry? t) {
    if (!isConnected) {
      return _statusChip('DISCONNECTED', Icons.link_off_rounded, ParkSenseColors.sensorError);
    }
    if (t == null) {
      return _statusChip('SUBSCRIBED', Icons.hourglass_top_rounded, ParkSenseColors.secondary);
    }
    if (isStale) {
      return _statusChip('DATA STALE', Icons.schedule_rounded, ParkSenseColors.sensorError);
    }
    return ParkingZoneBadge(
      zone: t.zone,
      showZoneColors: showZoneColors,
    );
  }

  Widget _statusChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(ParkSenseSpacing.pillRadius),
        border: Border.all(color: color.withAlpha(140)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: ParkSenseTypography.zoneBadge.copyWith(
              color: color,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  String _contextualMessage(bool hasLiveValid, ParkingTelemetry? t) {
    if (!isConnected) {
      return 'Connect to ParkSense in Devices or Settings for live readings.';
    }
    if (t == null) {
      return 'Subscribed to telemetry — waiting for first ESP32 packet.';
    }
    if (isStale) {
      return 'No recent BLE packet received. Previous reading cleared.';
    }
    if (t.isSensorError || t.zone == ParkingZone.sensorError) {
      return 'Sensor reading unavailable.';
    }
    if (!hasLiveValid) {
      return 'Invalid sensor measurement — waiting for valid echo.';
    }

    switch (t.zone) {
      case ParkingZone.safe:
        return 'Clear of obstacles.';
      case ParkingZone.caution:
        return 'Obstacle approaching.';
      case ParkingZone.warning:
        return 'Obstacle close.';
      case ParkingZone.danger:
        return 'Stop or move away from the obstacle.';
      case ParkingZone.sensorError:
        return 'Sensor reading unavailable.';
    }
  }
}

class _SegmentedGaugePainter extends CustomPainter {
  _SegmentedGaugePainter({
    required this.progress,
    required this.activeColor,
  });

  final double progress;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const totalSegments = 28;
    const startAngle = math.pi * 0.78;
    const sweepTotal = math.pi * 1.44;
    const gapRadians = 0.032;

    final center = Offset(size.width / 2, size.height / 2 + 8);
    final radius = math.min(size.width, size.height) / 2 - 12;
    final segmentSweep = (sweepTotal - gapRadians * (totalSegments - 1)) / totalSegments;
    final activeCount = (progress * totalSegments).round().clamp(0, totalSegments);

    for (int i = 0; i < totalSegments; i++) {
      final isActive = i < activeCount;
      final paint = Paint()
        ..color = isActive ? activeColor : ParkSenseColors.elevatedSurface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11.0
        ..strokeCap = StrokeCap.butt;

      final angle = startAngle + i * (segmentSweep + gapRadians);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        angle,
        segmentSweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}
