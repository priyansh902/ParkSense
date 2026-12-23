import 'parking_zone.dart';

class ParkingTelemetry {
  const ParkingTelemetry({
    required this.protocolVersion,
    required this.distanceCm,
    required this.zone,
    required this.isValid,
    required this.isSensorError,
    required this.consecutiveErrors,
    required this.sequence,
    required this.uptimeMs,
    required this.receivedAt,
    required this.isBinaryFormat,
  });

  final int protocolVersion;
  final double? distanceCm;
  final ParkingZone zone;
  final bool isValid;
  final bool isSensorError;
  final int consecutiveErrors;
  final int sequence;
  final int uptimeMs;
  final DateTime receivedAt;
  final bool isBinaryFormat;
}
