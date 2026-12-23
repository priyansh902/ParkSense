import 'package:flutter/material.dart';

import '../state/parksense_controller.dart';
import '../theme/parksense_colors.dart';
import '../theme/parksense_spacing.dart';

class ConnectionStatusIndicator extends StatelessWidget {
  const ConnectionStatusIndicator({
    super.key,
    required this.state,
  });

  final BleUiConnectionState state;

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    final String label;

    switch (state) {
      case BleUiConnectionState.connected:
        dotColor = ParkSenseColors.safe;
        label = 'Connected';
      case BleUiConnectionState.scanning:
        dotColor = ParkSenseColors.secondary;
        label = 'Scanning';
      case BleUiConnectionState.connecting:
        dotColor = ParkSenseColors.caution;
        label = 'Connecting';
      case BleUiConnectionState.discovering:
        dotColor = ParkSenseColors.caution;
        label = 'Discovering';
      case BleUiConnectionState.disconnected:
        dotColor = ParkSenseColors.sensorError;
        label = 'Disconnected';
    }

    return Semantics(
      label: 'BLE status: $label',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: ParkSenseSpacing.sm),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: dotColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
