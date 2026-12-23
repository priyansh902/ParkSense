import 'dart:convert';
import 'dart:typed_data';

import '../models/device_info.dart';
import '../models/parking_telemetry.dart';
import '../models/parking_zone.dart';
import 'ble_constants.dart';

class TelemetryDecoder {
  TelemetryDecoder._();

  static ParkingTelemetry decodeTelemetry(
    List<int> rawBytes, {
    DateTime? receivedAt,
  }) {
    if (rawBytes.isEmpty) {
      throw const FormatException('Empty telemetry payload');
    }

    final timestamp = receivedAt ?? DateTime.now();

    // Safely detect UTF-8 JSON object without assuming every payload is JSON.
    if (rawBytes.first == 0x7B) {
      return _decodeJsonTelemetry(rawBytes, timestamp);
    }

    return _decodeBinaryTelemetry(rawBytes, timestamp);
  }

  static ParkingTelemetry _decodeBinaryTelemetry(
    List<int> rawBytes,
    DateTime receivedAt,
  ) {
    if (rawBytes.length != BleConstants.binaryPayloadLength) {
      throw FormatException(
        'Invalid binary telemetry length: ${rawBytes.length} (expected ${BleConstants.binaryPayloadLength})',
      );
    }

    final data = ByteData.sublistView(Uint8List.fromList(rawBytes));
    final version = data.getUint8(0);
    if (version != BleConstants.protocolVersion) {
      throw FormatException('Unsupported protocol version: $version');
    }

    final flags = data.getUint8(1);
    final validFlag = (flags & 0x01) != 0;
    final sensorErrorFlag = (flags & 0x02) != 0;

    final zoneCode = data.getUint8(2);
    final zone = ParkingZone.fromCode(zoneCode);
    final consecutiveErrors = data.getUint8(3);
    final distanceTenths = data.getInt16(4, Endian.little);
    final sequence = data.getUint32(6, Endian.little);
    final uptimeMs = data.getUint32(10, Endian.little);

    final isSensorError = sensorErrorFlag || zone == ParkingZone.sensorError;
    final effectiveValid = validFlag && !isSensorError;

    double? distanceCm;
    if (effectiveValid) {
      if (distanceTenths < 0) {
        throw FormatException('Invalid negative distance in valid packet: $distanceTenths');
      }
      distanceCm = distanceTenths / 10.0;
    }

    return ParkingTelemetry(
      protocolVersion: version,
      distanceCm: distanceCm,
      zone: zone,
      isValid: effectiveValid,
      isSensorError: isSensorError,
      consecutiveErrors: consecutiveErrors,
      sequence: sequence,
      uptimeMs: uptimeMs,
      receivedAt: receivedAt,
      isBinaryFormat: true,
    );
  }

  static ParkingTelemetry _decodeJsonTelemetry(
    List<int> rawBytes,
    DateTime receivedAt,
  ) {
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(rawBytes));
    } catch (e) {
      throw FormatException('Malformed JSON telemetry: $e');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Telemetry JSON must be an object');
    }

    final version = _requireInt(decoded, 'v');
    if (version != BleConstants.protocolVersion) {
      throw FormatException('Unsupported protocol version: $version');
    }

    final zoneCode = _requireInt(decoded, 'z');
    final zone = ParkingZone.fromCode(zoneCode);
    final ok = _requireInt(decoded, 'ok');
    if (ok != 0 && ok != 1) {
      throw FormatException('Invalid ok flag: $ok');
    }

    final err = _requireInt(decoded, 'err');
    if (err < 0) {
      throw FormatException('Invalid consecutive error count: $err');
    }

    final seq = _requireInt(decoded, 'seq');
    if (seq < 0) {
      throw FormatException('Invalid sequence number: $seq');
    }

    final ms = _requireInt(decoded, 'ms');
    if (ms < 0) {
      throw FormatException('Invalid uptime ms: $ms');
    }

    final isSensorError = zone == ParkingZone.sensorError;
    final rawDist = decoded['d'];
    final effectiveValid = (ok == 1) && !isSensorError && (rawDist != null);

    double? distanceCm;
    if (effectiveValid) {
      if (rawDist is! num || rawDist < 0) {
        throw FormatException('Invalid distance value: $rawDist');
      }
      distanceCm = rawDist.toDouble();
    }

    return ParkingTelemetry(
      protocolVersion: version,
      distanceCm: distanceCm,
      zone: zone,
      isValid: effectiveValid,
      isSensorError: isSensorError,
      consecutiveErrors: err,
      sequence: seq,
      uptimeMs: ms,
      receivedAt: receivedAt,
      isBinaryFormat: false,
    );
  }

  static ParkSenseDeviceInfo decodeDeviceInfo(List<int> rawBytes) {
    final decoded = jsonDecode(utf8.decode(rawBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Device info JSON must be an object');
    }
    return ParkSenseDeviceInfo(
      protocolVersion: _requireInt(decoded, 'v'),
      firmwareVersion: _requireString(decoded, 'fw'),
      hardwareTarget: _requireString(decoded, 'hw'),
      sensorModel: _requireString(decoded, 'sensor'),
    );
  }

  static ThresholdConfig decodeThresholdConfig(List<int> rawBytes) {
    final decoded = jsonDecode(utf8.decode(rawBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Threshold config JSON must be an object');
    }
    return ThresholdConfig(
      protocolVersion: _requireInt(decoded, 'v'),
      safeCm: _requireNum(decoded, 'safe').toDouble(),
      warningCm: _requireNum(decoded, 'warn').toDouble(),
      dangerCm: _requireNum(decoded, 'danger').toDouble(),
    );
  }

  static int _requireInt(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is! int) {
      throw FormatException('Missing or invalid integer field "$key"');
    }
    return val;
  }

  static num _requireNum(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is! num) {
      throw FormatException('Missing or invalid numeric field "$key"');
    }
    return val;
  }

  static String _requireString(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is! String) {
      throw FormatException('Missing or invalid string field "$key"');
    }
    return val;
  }
}
