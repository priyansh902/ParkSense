import 'package:flutter/material.dart';

import '../models/parking_zone.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_components.dart';
import '../theme/parksense_spacing.dart';

class ParkingZoneLegend extends StatelessWidget {
  const ParkingZoneLegend({
    super.key,
    this.activeZone,
    this.showZoneColors = true,
  });

  final ParkingZone? activeZone;
  final bool showZoneColors;

  @override
  Widget build(BuildContext context) {
    const items = [
      (ParkingZone.safe, 'SAFE', '> 50 cm'),
      (ParkingZone.caution, 'CAUTION', '30–50 cm'),
      (ParkingZone.warning, 'WARNING', '15–30 cm'),
      (ParkingZone.danger, 'DANGER', '≤ 15 cm'),
    ];

    return ParkSenseCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ParkSenseSpacing.md,
        vertical: ParkSenseSpacing.md,
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = activeZone == item.$1;
          final color = showZoneColors
              ? ParkSenseColors.forZone(item.$1)
              : ParkSenseColors.secondaryText;

          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? color.withAlpha(32) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? color.withAlpha(170) : Colors.transparent,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.$2,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ParkSenseColors.primaryText,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.$3,
                    style: const TextStyle(
                      fontSize: 11,
                      color: ParkSenseColors.secondaryText,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
