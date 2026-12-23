import 'package:flutter/material.dart';

import '../models/device_info.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_components.dart';
import '../theme/parksense_spacing.dart';
import '../theme/parksense_typography.dart';

class DeviceInformationCard extends StatelessWidget {
  const DeviceInformationCard({
    super.key,
    required this.deviceInfo,
    required this.thresholdConfig,
  });

  final ParkSenseDeviceInfo? deviceInfo;
  final ThresholdConfig? thresholdConfig;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ParkSenseCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.memory_rounded, size: 18, color: ParkSenseColors.primary),
                  SizedBox(width: 8),
                  Text('Device Information', style: ParkSenseTypography.sectionHeading),
                ],
              ),
              const SizedBox(height: ParkSenseSpacing.md),
              _row('Firmware Version', deviceInfo?.firmwareVersion ?? 'Unavailable'),
              _row(
                'Protocol Version',
                deviceInfo != null ? 'v${deviceInfo!.protocolVersion}' : 'Unavailable',
              ),
              _row('Hardware Target', deviceInfo?.hardwareTarget ?? 'Unavailable'),
              _row('Sensor Type', deviceInfo?.sensorModel ?? 'Unavailable'),
            ],
          ),
        ),
        const SizedBox(height: ParkSenseSpacing.md),
        ParkSenseCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.tune_rounded, size: 18, color: ParkSenseColors.secondary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Thresholds (Read-Only)',
                      style: ParkSenseTypography.sectionHeading,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ParkSenseSpacing.md),
              _thresholdRow(
                'SAFE',
                ParkSenseColors.safe,
                thresholdConfig != null
                    ? '> ${thresholdConfig!.safeCm.toStringAsFixed(0)} cm'
                    : 'Unavailable',
              ),
              _thresholdRow(
                'CAUTION',
                ParkSenseColors.caution,
                thresholdConfig != null
                    ? '${thresholdConfig!.warningCm.toStringAsFixed(0)}–${thresholdConfig!.safeCm.toStringAsFixed(0)} cm'
                    : 'Unavailable',
              ),
              _thresholdRow(
                'WARNING',
                ParkSenseColors.warning,
                thresholdConfig != null
                    ? '${thresholdConfig!.dangerCm.toStringAsFixed(0)}–${thresholdConfig!.warningCm.toStringAsFixed(0)} cm'
                    : 'Unavailable',
              ),
              _thresholdRow(
                'DANGER',
                ParkSenseColors.danger,
                thresholdConfig != null
                    ? '≤ ${thresholdConfig!.dangerCm.toStringAsFixed(0)} cm'
                    : 'Unavailable',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: ParkSenseTypography.bodyMuted),
          Text(
            value,
            style: const TextStyle(
              color: ParkSenseColors.primaryText,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _thresholdRow(String label, Color dotColor, String range) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: ParkSenseColors.primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            range,
            style: const TextStyle(
              color: ParkSenseColors.secondaryText,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
