import 'package:flutter/material.dart';

import '../theme/parksense_colors.dart';
import '../theme/parksense_typography.dart';

class TelemetryMetric extends StatelessWidget {
  const TelemetryMetric({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ParkSenseColors.elevatedSurface.withAlpha(140),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ParkSenseColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: ParkSenseColors.secondaryText),
                const SizedBox(width: 5),
              ],
              Expanded(
                child: Text(
                  label,
                  style: ParkSenseTypography.metricLabel,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: ParkSenseTypography.metricValue.copyWith(
              color: valueColor ?? ParkSenseColors.primaryText,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
