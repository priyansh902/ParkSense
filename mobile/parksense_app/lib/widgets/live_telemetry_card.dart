import 'package:flutter/material.dart';

import '../models/parking_telemetry.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_components.dart';
import '../theme/parksense_spacing.dart';
import '../theme/parksense_typography.dart';
import 'telemetry_metric.dart';

class LiveTelemetryCard extends StatelessWidget {
  const LiveTelemetryCard({
    super.key,
    required this.isConnected,
    required this.isStale,
    required this.telemetry,
  });

  final bool isConnected;
  final bool isStale;
  final ParkingTelemetry? telemetry;

  @override
  Widget build(BuildContext context) {
    final t = telemetry;
    final String validityLabel;
    final Color validityColor;

    if (!isConnected) {
      validityLabel = 'Disconnected';
      validityColor = ParkSenseColors.sensorError;
    } else if (t == null) {
      validityLabel = 'Waiting';
      validityColor = ParkSenseColors.secondary;
    } else if (isStale) {
      validityLabel = 'Stale (> 3s)';
      validityColor = ParkSenseColors.sensorError;
    } else if (t.isSensorError) {
      validityLabel = 'Sensor Error';
      validityColor = ParkSenseColors.danger;
    } else if (t.isValid) {
      validityLabel = 'Valid';
      validityColor = ParkSenseColors.safe;
    } else {
      validityLabel = 'Invalid (err ${t.consecutiveErrors})';
      validityColor = ParkSenseColors.caution;
    }

    final freshnessText = !isConnected || t == null
        ? '—'
        : isStale
            ? 'Timed out'
            : _formatFreshness(t.receivedAt);

    final formatText = t == null
        ? '—'
        : (t.isBinaryFormat ? 'Binary (14B)' : 'JSON');

    return ParkSenseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.show_chart_rounded,
                size: 18,
                color: ParkSenseColors.primary,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Live Telemetry',
                  style: ParkSenseTypography.sectionHeading,
                ),
              ),
              if (isConnected && t != null && !isStale)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ParkSenseColors.safe.withAlpha(28),
                    borderRadius: BorderRadius.circular(ParkSenseSpacing.pillRadius),
                  ),
                  child: const Text(
                    'Live',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ParkSenseColors.safe,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: ParkSenseSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 520 ? 3 : 2;
              const spacing = ParkSenseSpacing.sm;
              final itemWidth =
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: TelemetryMetric(
                      label: 'Sensor Validity',
                      value: validityLabel,
                      icon: Icons.verified_outlined,
                      valueColor: validityColor,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: TelemetryMetric(
                      label: 'Sequence',
                      value: isConnected && t != null ? '#${t.sequence}' : '—',
                      icon: Icons.tag_rounded,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: TelemetryMetric(
                      label: 'ESP32 Uptime',
                      value: isConnected && t != null
                          ? '${(t.uptimeMs / 1000.0).toStringAsFixed(1)} s'
                          : '—',
                      icon: Icons.timer_outlined,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: TelemetryMetric(
                      label: 'Last Update',
                      value: freshnessText,
                      icon: Icons.update_rounded,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: TelemetryMetric(
                      label: 'Payload Format',
                      value: isConnected ? formatText : '—',
                      icon: Icons.data_object_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _formatFreshness(DateTime receivedAt) {
    final diff = DateTime.now().difference(receivedAt);
    if (diff.inSeconds < 2) return 'Just now';
    return '${diff.inSeconds}s ago';
  }
}
