import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:universal_ble/universal_ble.dart';

import '../models/device_info.dart';
import '../models/parking_telemetry.dart';
import 'ble_constants.dart';
import 'telemetry_decoder.dart';

class DiscoveredParkSenseDevice {
  const DiscoveredParkSenseDevice({
    required this.deviceId,
    required this.name,
    required this.rssi,
  });

  final String deviceId;
  final String name;
  final int? rssi;
}

class BleConnectionService {
  Stream<AvailabilityState> get availabilityStream =>
      UniversalBle.availabilityStream;

  Future<AvailabilityState> getAvailabilityState() =>
      UniversalBle.getBluetoothAvailabilityState();

  Stream<DiscoveredParkSenseDevice> get scanStream {
    return UniversalBle.scanStream.where((device) {
      final name = (device.name ?? '').trim();
      final matchesName = name == BleConstants.deviceName;
      final matchesService = device.services.any(
        (s) => s.toLowerCase() == BleConstants.serviceUuid,
      );
      // On Web, user explicitly selects the device in Chrome's chooser filtered by service UUID.
      return kIsWeb || matchesName || matchesService;
    }).map((device) {
      final name = (device.name ?? '').trim();
      return DiscoveredParkSenseDevice(
        deviceId: device.deviceId,
        name: name.isNotEmpty ? name : BleConstants.deviceName,
        rssi: device.rssi,
      );
    });
  }

  Stream<bool> connectionStream(String deviceId) =>
      UniversalBle.connectionStream(deviceId);

  Future<bool> ensurePermissions() async {
    if (kIsWeb || !Platform.isAndroid) {
      return true;
    }

    try {
      final alreadyGranted = await UniversalBle.hasPermissions();
      if (alreadyGranted) {
        return true;
      }
      await UniversalBle.requestPermissions();
      return await UniversalBle.hasPermissions();
    } catch (_) {
      return false;
    }
  }

  Future<void> startScan() async {
    await UniversalBle.startScan(
      scanFilter: ScanFilter(
        withServices: const [BleConstants.serviceUuid],
      ),
      platformConfig: PlatformConfig(
        web: WebOptions(
          optionalServices: const [BleConstants.serviceUuid],
        ),
      ),
    );
  }

  Future<void> stopScan() async {
    try {
      await UniversalBle.stopScan();
    } catch (_) {
      // Ignore if scan is already stopped or unsupported on Web.
    }
  }

  Future<void> connect(String deviceId) async {
    await UniversalBle.connect(
      deviceId,
      timeout: BleConstants.connectTimeout,
      autoConnect: false,
    );

    if (!kIsWeb && Platform.isAndroid) {
      try {
        await UniversalBle.requestMtu(deviceId, BleConstants.preferredMtu);
      } catch (_) {
        // Firmware automatically falls back to 14-byte binary if MTU remains 23.
      }
    }
  }

  Future<void> disconnect(String deviceId) async {
    await UniversalBle.disconnect(deviceId);
  }

  Future<({
    ParkSenseDeviceInfo? deviceInfo,
    ThresholdConfig? thresholdConfig,
  })> discoverAndReadMetadata(String deviceId) async {
    final services = await UniversalBle.discoverServices(deviceId);

    BleService? parkSenseService;
    for (final s in services) {
      if (s.uuid.toLowerCase() == BleConstants.serviceUuid) {
        parkSenseService = s;
        break;
      }
    }

    if (parkSenseService == null) {
      throw const FormatException('ParkSense GATT service not found on device');
    }

    var hasTelemetry = false;
    var hasDeviceInfo = false;
    var hasThresholdConfig = false;

    for (final c in parkSenseService.characteristics) {
      final uuid = c.uuid.toLowerCase();
      if (uuid == BleConstants.telemetryCharUuid) {
        hasTelemetry = true;
      } else if (uuid == BleConstants.deviceInfoCharUuid) {
        hasDeviceInfo = true;
      } else if (uuid == BleConstants.thresholdConfigCharUuid) {
        hasThresholdConfig = true;
      }
    }

    if (!hasTelemetry) {
      throw const FormatException('Parking Telemetry characteristic not found');
    }

    ParkSenseDeviceInfo? deviceInfo;
    if (hasDeviceInfo) {
      try {
        final rawInfo = await UniversalBle.read(
          deviceId,
          BleConstants.serviceUuid,
          BleConstants.deviceInfoCharUuid,
        );
        if (rawInfo.isNotEmpty) {
          deviceInfo = TelemetryDecoder.decodeDeviceInfo(rawInfo);
        }
      } catch (_) {
        // Non-fatal: continue with telemetry even if metadata decode fails.
      }
    }

    ThresholdConfig? thresholdConfig;
    if (hasThresholdConfig) {
      try {
        final rawThresh = await UniversalBle.read(
          deviceId,
          BleConstants.serviceUuid,
          BleConstants.thresholdConfigCharUuid,
        );
        if (rawThresh.isNotEmpty) {
          thresholdConfig = TelemetryDecoder.decodeThresholdConfig(rawThresh);
        }
      } catch (_) {
        // Non-fatal: continue with telemetry even if metadata decode fails.
      }
    }

    return (
      deviceInfo: deviceInfo,
      thresholdConfig: thresholdConfig,
    );
  }

  Future<StreamSubscription<Uint8List>> subscribeTelemetry(
    String deviceId,
    void Function(ParkingTelemetry telemetry) onData,
    void Function(Object error) onDecodeError,
  ) async {
    await UniversalBle.subscribeNotifications(
      deviceId,
      BleConstants.serviceUuid,
      BleConstants.telemetryCharUuid,
    );

    return UniversalBle.characteristicValueStream(
      deviceId,
      BleConstants.telemetryCharUuid,
      serviceId: BleConstants.serviceUuid,
    ).listen((bytes) {
      try {
        final decoded = TelemetryDecoder.decodeTelemetry(bytes);
        onData(decoded);
      } catch (e) {
        onDecodeError(e);
      }
    });
  }

  Future<void> unsubscribeTelemetry(String deviceId) async {
    try {
      await UniversalBle.unsubscribe(
        deviceId,
        BleConstants.serviceUuid,
        BleConstants.telemetryCharUuid,
      );
    } catch (_) {}
  }
}
