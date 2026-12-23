import 'package:flutter/material.dart';

import '../state/parksense_controller.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_components.dart';
import '../theme/parksense_spacing.dart';
import '../theme/parksense_typography.dart';
import '../widgets/connection_status_indicator.dart';
import '../widgets/device_information_card.dart';

class DeviceDetailsScreen extends StatelessWidget {
  const DeviceDetailsScreen({
    super.key,
    required this.controller,
    required this.onNavigateToConnect,
  });

  final ParkSenseController controller;
  final VoidCallback onNavigateToConnect;

  @override
  Widget build(BuildContext context) {
    final isConnected = controller.isConnected;
    final telemetry = controller.latestTelemetry;
    final isStale = controller.isTelemetryStale;
    final deviceName = controller.activeDevice?.name ?? 'ParkSense';

    final heroCard = ParkSenseCard(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          ParkSenseColors.elevatedSurface,
          ParkSenseColors.surface,
        ],
      ),
      borderColor: isConnected
          ? ParkSenseColors.primary.withAlpha(110)
          : ParkSenseColors.border,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: ParkSenseColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ParkSenseColors.border),
            ),
            child: const Icon(
              Icons.developer_board_rounded,
              color: ParkSenseColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: ParkSenseSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deviceName, style: ParkSenseTypography.appTitle),
                const SizedBox(height: 4),
                ConnectionStatusIndicator(state: controller.connectionState),
                const SizedBox(height: 2),
                const Text(
                  'ESP32 Parking Sensor',
                  style: ParkSenseTypography.bodyMuted,
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: isConnected ? controller.disconnect : onNavigateToConnect,
            child: Text(isConnected ? 'Disconnect' : 'Connect'),
          ),
        ],
      ),
    );

    final infoCard = DeviceInformationCard(
      deviceInfo: isConnected ? controller.deviceInfo : null,
      thresholdConfig: isConnected ? controller.thresholdConfig : null,
    );

    final lastTelemetryCard = ParkSenseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history_toggle_off_rounded,
                  size: 18, color: ParkSenseColors.primary),
              SizedBox(width: 8),
              Text('Last Telemetry', style: ParkSenseTypography.sectionHeading),
            ],
          ),
          const SizedBox(height: ParkSenseSpacing.md),
          _row(
            'Last Update',
            !isConnected || telemetry == null
                ? 'Unavailable'
                : isStale
                    ? 'Stale (> 3s)'
                    : _formatAge(telemetry.receivedAt),
          ),
          _row(
            'Sequence',
            isConnected && telemetry != null
                ? '#${telemetry.sequence}'
                : 'Unavailable',
          ),
          _row(
            'ESP32 Uptime',
            isConnected && telemetry != null
                ? '${(telemetry.uptimeMs / 1000.0).toStringAsFixed(1)} s'
                : 'Unavailable',
          ),
          _row(
            'Sensor Validity',
            !isConnected || telemetry == null
                ? 'Unavailable'
                : isStale
                    ? 'Stale'
                    : (telemetry.isValid ? 'Valid' : 'Invalid'),
          ),
          _row(
            'Consecutive Errors',
            isConnected && telemetry != null
                ? '${telemetry.consecutiveErrors}'
                : 'Unavailable',
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= ParkSenseSpacing.desktopBreakpoint;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(ParkSenseSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Device Details', style: ParkSenseTypography.appTitle),
              const SizedBox(height: ParkSenseSpacing.lg),
              heroCard,
              const SizedBox(height: ParkSenseSpacing.md),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: infoCard),
                    const SizedBox(width: ParkSenseSpacing.md),
                    Expanded(child: lastTelemetryCard),
                  ],
                )
              else ...[
                infoCard,
                const SizedBox(height: ParkSenseSpacing.md),
                lastTelemetryCard,
              ],
            ],
          ),
        );
      },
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

  String _formatAge(DateTime receivedAt) {
    final diff = DateTime.now().difference(receivedAt);
    if (diff.inSeconds < 2) return 'Just now';
    return '${diff.inSeconds}s ago';
  }
}
