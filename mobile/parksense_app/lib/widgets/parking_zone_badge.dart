import 'package:flutter/material.dart';

import '../models/parking_zone.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_spacing.dart';
import '../theme/parksense_typography.dart';

class ParkingZoneBadge extends StatelessWidget {
  const ParkingZoneBadge({
    super.key,
    required this.zone,
    this.showZoneColors = true,
  });

  final ParkingZone zone;
  final bool showZoneColors;

  @override
  Widget build(BuildContext context) {
    final color = showZoneColors
        ? ParkSenseColors.forZone(zone)
        : ParkSenseColors.secondaryText;

    return Semantics(
      label: 'Parking zone ${zone.label}',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: ParkSenseSpacing.lg,
          vertical: ParkSenseSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: color.withAlpha(36),
          borderRadius: BorderRadius.circular(ParkSenseSpacing.pillRadius),
          border: Border.all(color: color.withAlpha(180), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_iconForZone(zone), color: color, size: 18),
            const SizedBox(width: ParkSenseSpacing.sm),
            Text(
              zone.label,
              style: ParkSenseTypography.zoneBadge.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForZone(ParkingZone zone) {
    switch (zone) {
      case ParkingZone.safe:
        return Icons.check_circle_rounded;
      case ParkingZone.caution:
        return Icons.info_rounded;
      case ParkingZone.warning:
        return Icons.warning_amber_rounded;
      case ParkingZone.danger:
        return Icons.dangerous_rounded;
      case ParkingZone.sensorError:
        return Icons.sensors_off_rounded;
    }
  }
}
