import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:parksense_app/ble/telemetry_decoder.dart';
import 'package:parksense_app/models/parking_zone.dart';

List<int> _buildBinaryPacket({
  int version = 1,
  int flags = 0x01,
  int zone = 0,
  int errors = 0,
  int distanceTenths = 245,
  int sequence = 42,
  int uptimeMs = 12340,
}) {
  final data = ByteData(14);
  data.setUint8(0, version);
  data.setUint8(1, flags);
  data.setUint8(2, zone);
  data.setUint8(3, errors);
  data.setInt16(4, distanceTenths, Endian.little);
  data.setUint32(6, sequence, Endian.little);
  data.setUint32(10, uptimeMs, Endian.little);
  return data.buffer.asUint8List();
}

void main() {
  group('TelemetryDecoder - 14 Required Protocol Scenarios', () {
    test('1. decodes valid 14-byte little-endian binary telemetry', () {
      final bytes = _buildBinaryPacket(
        version: 1,
        flags: 0x01,
        zone: 2,
        errors: 0,
        distanceTenths: 245,
        sequence: 42,
        uptimeMs: 12340,
      );

      final result = TelemetryDecoder.decodeTelemetry(bytes);
      expect(result.isBinaryFormat, isTrue);
      expect(result.protocolVersion, 1);
      expect(result.isValid, isTrue);
      expect(result.isSensorError, isFalse);
      expect(result.zone, ParkingZone.warning);
      expect(result.distanceCm, closeTo(24.5, 0.001));
    });

    test('2. decodes valid JSON telemetry', () {
      final raw = utf8.encode(
        '{"v":1,"d":24.5,"z":2,"ok":1,"err":0,"seq":42,"ms":12340}',
      );
      final decoded = TelemetryDecoder.decodeTelemetry(raw);
      expect(decoded.isBinaryFormat, isFalse);
      expect(decoded.protocolVersion, 1);
      expect(decoded.distanceCm, closeTo(24.5, 0.001));
      expect(decoded.zone, ParkingZone.warning);
      expect(decoded.isValid, isTrue);
    });

    test('3. decodes all five parking zones', () {
      for (var z = 0; z <= 4; z++) {
        final isErr = z == 4;
        final bytes = _buildBinaryPacket(
          flags: isErr ? 0x02 : 0x01,
          zone: z,
          distanceTenths: isErr ? -1 : 200,
        );
        final decoded = TelemetryDecoder.decodeTelemetry(bytes);
        expect(decoded.zone.code, z);
      }
    });

    test('4. rejects invalid payload lengths', () {
      expect(() => TelemetryDecoder.decodeTelemetry([]), throwsFormatException);
      expect(() => TelemetryDecoder.decodeTelemetry([1, 2, 3]), throwsFormatException);
      expect(
        () => TelemetryDecoder.decodeTelemetry(List<int>.filled(15, 0)),
        throwsFormatException,
      );
    });

    test('5. rejects unsupported protocol version', () {
      final binBad = _buildBinaryPacket(version: 2);
      expect(() => TelemetryDecoder.decodeTelemetry(binBad), throwsFormatException);

      final jsonBad = utf8.encode(
        '{"v":99,"d":24.5,"z":2,"ok":1,"err":0,"seq":1,"ms":100}',
      );
      expect(() => TelemetryDecoder.decodeTelemetry(jsonBad), throwsFormatException);
    });

    test('6. rejects invalid zone values', () {
      final binBad = _buildBinaryPacket(zone: 9);
      expect(() => TelemetryDecoder.decodeTelemetry(binBad), throwsFormatException);

      final jsonBad = utf8.encode(
        '{"v":1,"d":24.5,"z":7,"ok":1,"err":0,"seq":1,"ms":100}',
      );
      expect(() => TelemetryDecoder.decodeTelemetry(jsonBad), throwsFormatException);
    });

    test('7. handles invalid measurement without exposing stale distance', () {
      final binInvalid = _buildBinaryPacket(
        flags: 0x00,
        zone: 1,
        errors: 2,
        distanceTenths: 350,
      );
      final decodedBin = TelemetryDecoder.decodeTelemetry(binInvalid);
      expect(decodedBin.isValid, isFalse);
      expect(decodedBin.distanceCm, isNull);
      expect(decodedBin.consecutiveErrors, 2);

      final jsonInvalid = utf8.encode(
        '{"v":1,"d":null,"z":4,"ok":0,"err":5,"seq":43,"ms":12440}',
      );
      final decodedJson = TelemetryDecoder.decodeTelemetry(jsonInvalid);
      expect(decodedJson.isValid, isFalse);
      expect(decodedJson.isSensorError, isTrue);
      expect(decodedJson.distanceCm, isNull);
    });

    test('8. handles signed distance conversion and rejects negative valid distance', () {
      final validSigned = _buildBinaryPacket(flags: 0x01, zone: 3, distanceTenths: 150);
      expect(TelemetryDecoder.decodeTelemetry(validSigned).distanceCm, closeTo(15.0, 0.001));

      final negativeValid = _buildBinaryPacket(flags: 0x01, zone: 3, distanceTenths: -1);
      expect(() => TelemetryDecoder.decodeTelemetry(negativeValid), throwsFormatException);
    });

    test('9. decodes little-endian sequence number', () {
      final bytes = _buildBinaryPacket(sequence: 0x12345678);
      final decoded = TelemetryDecoder.decodeTelemetry(bytes);
      expect(decoded.sequence, 0x12345678);
    });

    test('10. decodes little-endian uptime in milliseconds', () {
      final bytes = _buildBinaryPacket(uptimeMs: 0x00ABCDEF);
      final decoded = TelemetryDecoder.decodeTelemetry(bytes);
      expect(decoded.uptimeMs, 0x00ABCDEF);
    });

    test('11. rejects malformed JSON payloads', () {
      final malformed = utf8.encode('{"v":1,"d":24.5');
      expect(() => TelemetryDecoder.decodeTelemetry(malformed), throwsFormatException);

      final nonObject = utf8.encode('[1, 2, 3]');
      expect(() => TelemetryDecoder.decodeTelemetry(nonObject), throwsFormatException);
    });

    test('12. handles unknown/extra flag bits safely while honoring bits 0 and 1', () {
      final extraFlags = _buildBinaryPacket(
        flags: 0x81, // bit 0 valid + unknown high bit 7
        zone: 0,
        distanceTenths: 600,
      );
      final decoded = TelemetryDecoder.decodeTelemetry(extraFlags);
      expect(decoded.isValid, isTrue);
      expect(decoded.isSensorError, isFalse);
      expect(decoded.distanceCm, closeTo(60.0, 0.001));
    });

    test('13. preserves receivedAt timestamp for stale telemetry detection', () {
      final past = DateTime.now().subtract(const Duration(seconds: 5));
      final bytes = _buildBinaryPacket();
      final decoded = TelemetryDecoder.decodeTelemetry(bytes, receivedAt: past);
      expect(decoded.receivedAt, past);
      expect(DateTime.now().difference(decoded.receivedAt).inSeconds >= 5, isTrue);
    });

    test('14. decodes monotonic sequence numbers across consecutive packets', () {
      final p1 = TelemetryDecoder.decodeTelemetry(_buildBinaryPacket(sequence: 100));
      final p2 = TelemetryDecoder.decodeTelemetry(_buildBinaryPacket(sequence: 101));
      expect(p2.sequence, greaterThan(p1.sequence));
    });
  });

  group('TelemetryDecoder - Metadata', () {
    test('decodes device info and threshold config JSON', () {
      final infoBytes = utf8.encode(
        '{"v":1,"fw":"0.4.2","hw":"esp32dev","sensor":"HC-SR04"}',
      );
      final info = TelemetryDecoder.decodeDeviceInfo(infoBytes);
      expect(info.firmwareVersion, '0.4.2');
      expect(info.hardwareTarget, 'esp32dev');
      expect(info.sensorModel, 'HC-SR04');

      final threshBytes = utf8.encode(
        '{"v":1,"safe":50.0,"warn":30.0,"danger":15.0}',
      );
      final thresh = TelemetryDecoder.decodeThresholdConfig(threshBytes);
      expect(thresh.safeCm, closeTo(50.0, 0.001));
      expect(thresh.warningCm, closeTo(30.0, 0.001));
      expect(thresh.dangerCm, closeTo(15.0, 0.001));
    });
  });
}
