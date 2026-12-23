class ParkSenseDeviceInfo {
  const ParkSenseDeviceInfo({
    required this.protocolVersion,
    required this.firmwareVersion,
    required this.hardwareTarget,
    required this.sensorModel,
  });

  final int protocolVersion;
  final String firmwareVersion;
  final String hardwareTarget;
  final String sensorModel;
}

class ThresholdConfig {
  const ThresholdConfig({
    required this.protocolVersion,
    required this.safeCm,
    required this.warningCm,
    required this.dangerCm,
  });

  final int protocolVersion;
  final double safeCm;
  final double warningCm;
  final double dangerCm;
}
