import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:universal_ble/universal_ble.dart';

import '../state/parksense_controller.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_spacing.dart';
import '../theme/parksense_typography.dart';
import '../widgets/ble_connection_card.dart';
import '../widgets/settings_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final ParkSenseController controller;

  @override
  Widget build(BuildContext context) {
    final isConnected = controller.isConnected;
    final isScanning = controller.isScanning;
    final busy = controller.connectionState == BleUiConnectionState.connecting ||
        controller.connectionState == BleUiConnectionState.discovering;

    final bluetoothSection = SettingsSection(
      title: 'Bluetooth Connection',
      icon: Icons.bluetooth_rounded,
      children: [
        BleConnectionCard(
          connectionState: controller.connectionState,
          deviceName: controller.activeDevice?.name,
        ),
        const SizedBox(height: ParkSenseSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Adapter Status', style: ParkSenseTypography.bodyMuted),
            Text(
              _adapterLabel(controller.adapterState),
              style: const TextStyle(
                color: ParkSenseColors.primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        if (controller.statusMessage != null) ...[
          const SizedBox(height: ParkSenseSpacing.md),
          Container(
            padding: const EdgeInsets.all(ParkSenseSpacing.md),
            decoration: BoxDecoration(
              color: ParkSenseColors.elevatedSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ParkSenseColors.secondary.withAlpha(110)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 18, color: ParkSenseColors.secondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    controller.statusMessage!,
                    style: const TextStyle(
                      color: ParkSenseColors.primaryText,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: ParkSenseSpacing.md),
        Wrap(
          spacing: ParkSenseSpacing.sm,
          runSpacing: ParkSenseSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: (busy || isConnected)
                  ? null
                  : (isScanning ? controller.stopScan : controller.startScan),
              icon: Icon(
                  isScanning ? Icons.stop_rounded : Icons.bluetooth_searching),
              label: Text(isScanning ? 'Stop Scan' : 'Scan for Devices'),
            ),
            if (isConnected)
              OutlinedButton.icon(
                onPressed: controller.disconnect,
                icon: const Icon(Icons.link_off_rounded,
                    color: ParkSenseColors.danger),
                label: const Text('Disconnect'),
              )
            else if (controller.activeDevice != null && !busy && !isScanning)
              OutlinedButton.icon(
                onPressed: controller.reconnect,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reconnect'),
              ),
          ],
        ),
        if (isScanning || busy) ...[
          const SizedBox(height: ParkSenseSpacing.md),
          const LinearProgressIndicator(),
        ],
        if (controller.discoveredDevices.isNotEmpty && !isConnected) ...[
          const SizedBox(height: ParkSenseSpacing.md),
          const Text('Discovered Devices', style: ParkSenseTypography.metricLabel),
          const SizedBox(height: ParkSenseSpacing.sm),
          ...controller.discoveredDevices.map((device) {
            final rssiText =
                device.rssi != null ? ' • RSSI ${device.rssi} dBm' : '';
            return Container(
              margin: const EdgeInsets.only(bottom: ParkSenseSpacing.sm),
              padding: const EdgeInsets.symmetric(
                horizontal: ParkSenseSpacing.md,
                vertical: ParkSenseSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: ParkSenseColors.elevatedSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ParkSenseColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.sensors, color: ParkSenseColors.primary),
                  const SizedBox(width: ParkSenseSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.name,
                          style: const TextStyle(
                            color: ParkSenseColors.primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${device.deviceId}$rssiText',
                          style: ParkSenseTypography.metricLabel,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed:
                        busy ? null : () => controller.connectToDevice(device),
                    child: const Text('Connect'),
                  ),
                ],
              ),
            );
          }),
        ],
        const SizedBox(height: ParkSenseSpacing.md),
        Text(
          kIsWeb
              ? 'Chrome Web Bluetooth: Tap "Scan for Devices" and select ParkSense in the browser chooser. Only one client can connect at a time.'
              : 'Keep ParkSense powered on and tap "Scan for Devices". Only one client can connect at a time.',
          style: ParkSenseTypography.bodyMuted,
        ),
      ],
    );

    final preferencesSection = SettingsSection(
      title: 'App Preferences',
      icon: Icons.palette_outlined,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Show Zone Color Indicators',
            style: TextStyle(
              color: ParkSenseColors.primaryText,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          subtitle: const Text(
            'Tint gauge, badge, and legend by active parking zone',
            style: ParkSenseTypography.metricLabel,
          ),
          value: controller.showZoneColors,
          onChanged: controller.setShowZoneColors,
        ),
      ],
    );

    final aboutSection = SettingsSection(
      title: 'About',
      icon: Icons.info_outline_rounded,
      children: [
        _aboutRow('Application', 'ParkSense — Smart Parking Assistance'),
        _aboutRow('App Version', '1.0.0+1'),
        _aboutRow('BLE Stack', 'universal_ble 3.5.1 (BSD 3-Clause)'),
        _aboutRow('Target Hardware', 'ESP32 + HC-SR04 (Protocol v1)'),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= ParkSenseSpacing.desktopBreakpoint;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(ParkSenseSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Settings', style: ParkSenseTypography.appTitle),
              const SizedBox(height: ParkSenseSpacing.lg),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: bluetoothSection),
                    const SizedBox(width: ParkSenseSpacing.md),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          preferencesSection,
                          const SizedBox(height: ParkSenseSpacing.md),
                          aboutSection,
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                bluetoothSection,
                const SizedBox(height: ParkSenseSpacing.md),
                preferencesSection,
                const SizedBox(height: ParkSenseSpacing.md),
                aboutSection,
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _aboutRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: ParkSenseTypography.bodyMuted),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: ParkSenseColors.primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _adapterLabel(AvailabilityState state) {
    switch (state) {
      case AvailabilityState.poweredOn:
        return 'Enabled';
      case AvailabilityState.poweredOff:
        return 'Disabled';
      case AvailabilityState.unauthorized:
        return 'Unauthorized';
      case AvailabilityState.unsupported:
        return 'Unsupported';
      case AvailabilityState.resetting:
        return 'Resetting...';
      case AvailabilityState.unknown:
        return 'Unknown';
    }
  }
}
