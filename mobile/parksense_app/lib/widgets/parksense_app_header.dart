import 'package:flutter/material.dart';

import '../theme/parksense_colors.dart';
import '../theme/parksense_spacing.dart';
import '../theme/parksense_typography.dart';

class ParkSenseAppHeader extends StatelessWidget {
  const ParkSenseAppHeader({
    super.key,
    this.trailing,
  });

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                ParkSenseColors.elevatedSurface,
                ParkSenseColors.surface,
              ],
            ),
            border: Border.all(color: ParkSenseColors.primary.withAlpha(120)),
          ),
          child: const Icon(
            Icons.directions_car_filled_rounded,
            color: ParkSenseColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: ParkSenseSpacing.md),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ParkSense', style: ParkSenseTypography.appTitle),
              Text(
                'Smart Parking Assistance',
                style: ParkSenseTypography.appSubtitle,
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
