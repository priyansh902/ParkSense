import 'package:flutter/material.dart';

import '../state/parksense_controller.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_components.dart';
import '../theme/parksense_spacing.dart';
import 'connection_status_indicator.dart';

class BleConnectionCard extends StatelessWidget {
  const BleConnectionCard({
    super.key,
    required this.connectionState,
    required this.deviceName,
    this.onActionPressed,
  });

  final BleUiConnectionState connectionState;
  final String? deviceName;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final isConnected = connectionState == BleUiConnectionState.connected;
    final isBusy = connectionState == BleUiConnectionState.scanning ||
        connectionState == BleUiConnectionState.connecting ||
        connectionState == BleUiConnectionState.discovering;

    final statusText = isConnected
        ? 'Connected (${deviceName ?? 'ParkSense'})'
        : isBusy
            ? _busyLabel(connectionState)
            : 'Disconnected — No active BLE link';

    return ParkSenseCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ParkSenseSpacing.lg,
        vertical: ParkSenseSpacing.md,
      ),
      borderColor: isConnected
          ? ParkSenseColors.primary.withAlpha(110)
          : ParkSenseColors.border,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: (isConnected
                      ? ParkSenseColors.primary
                      : ParkSenseColors.sensorError)
                  .withAlpha(28),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
              color: isConnected
                  ? ParkSenseColors.primary
                  : ParkSenseColors.secondaryText,
              size: 19,
            ),
          ),
          const SizedBox(width: ParkSenseSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConnectionStatusIndicator(state: connectionState),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: const TextStyle(
                    color: ParkSenseColors.primaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onActionPressed != null)
            TextButton(
              onPressed: isBusy ? null : onActionPressed,
              child: Text(isConnected ? 'Disconnect' : 'Connect'),
            ),
        ],
      ),
    );
  }

  String _busyLabel(BleUiConnectionState state) {
    switch (state) {
      case BleUiConnectionState.scanning:
        return 'Scanning for ParkSense...';
      case BleUiConnectionState.connecting:
        return 'Connecting to ESP32...';
      case BleUiConnectionState.discovering:
        return 'Discovering GATT services...';
      case BleUiConnectionState.connected:
      case BleUiConnectionState.disconnected:
        return '';
    }
  }
}
