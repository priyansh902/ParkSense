import 'package:flutter/material.dart';

import '../state/parksense_controller.dart';
import '../theme/parksense_spacing.dart';
import '../widgets/ble_connection_card.dart';
import '../widgets/live_telemetry_card.dart';
import '../widgets/parking_distance_gauge.dart';
import '../widgets/parking_zone_legend.dart';
import '../widgets/parksense_app_header.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateToConnect,
  });

  final ParkSenseController controller;
  final VoidCallback onNavigateToConnect;

  @override
  Widget build(BuildContext context) {
    final telemetry = controller.latestTelemetry;
    final isConnected = controller.isConnected;
    final isStale = controller.isTelemetryStale;
    final activeZone = (isConnected && !isStale) ? telemetry?.zone : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= ParkSenseSpacing.desktopBreakpoint;

        final header = ParkSenseAppHeader(
          trailing: IconButton(
            tooltip: 'Bluetooth Settings',
            onPressed: onNavigateToConnect,
            icon: const Icon(Icons.bluetooth_searching_rounded),
          ),
        );

        final connectionCard = BleConnectionCard(
          connectionState: controller.connectionState,
          deviceName: controller.activeDevice?.name,
          onActionPressed:
              isConnected ? controller.disconnect : onNavigateToConnect,
        );

        final gauge = ParkingDistanceGauge(
          isConnected: isConnected,
          isStale: isStale,
          telemetry: telemetry,
          showZoneColors: controller.showZoneColors,
        );

        final legend = ParkingZoneLegend(
          activeZone: activeZone,
          showZoneColors: controller.showZoneColors,
        );

        final liveCard = LiveTelemetryCard(
          isConnected: isConnected,
          isStale: isStale,
          telemetry: telemetry,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(ParkSenseSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: ParkSenseSpacing.lg),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          gauge,
                          const SizedBox(height: ParkSenseSpacing.md),
                          legend,
                        ],
                      ),
                    ),
                    const SizedBox(width: ParkSenseSpacing.lg),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          connectionCard,
                          const SizedBox(height: ParkSenseSpacing.md),
                          liveCard,
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                connectionCard,
                const SizedBox(height: ParkSenseSpacing.md),
                gauge,
                const SizedBox(height: ParkSenseSpacing.md),
                legend,
                const SizedBox(height: ParkSenseSpacing.md),
                liveCard,
              ],
            ],
          ),
        );
      },
    );
  }
}
