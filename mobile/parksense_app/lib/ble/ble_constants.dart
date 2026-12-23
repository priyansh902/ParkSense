class BleConstants {
  BleConstants._();

  static const String deviceName = 'ParkSense';
  static const int protocolVersion = 1;
  static const int binaryPayloadLength = 14;
  static const int preferredMtu = 185;

  static const String serviceUuid = '7a4b0001-6f3c-4d8e-9b2a-1e5f8c3d0000';
  static const String telemetryCharUuid = '7a4b0002-6f3c-4d8e-9b2a-1e5f8c3d0000';
  static const String deviceInfoCharUuid = '7a4b0003-6f3c-4d8e-9b2a-1e5f8c3d0000';
  static const String thresholdConfigCharUuid = '7a4b0004-6f3c-4d8e-9b2a-1e5f8c3d0000';

  static const Duration scanTimeout = Duration(seconds: 10);
  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration telemetryStaleTimeout = Duration(seconds: 3);
}
