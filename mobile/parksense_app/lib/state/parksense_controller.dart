import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:universal_ble/universal_ble.dart';

import '../ble/ble_connection_service.dart';
import '../ble/ble_constants.dart';
import '../models/device_info.dart';
import '../models/parking_telemetry.dart';

enum BleUiConnectionState {
  disconnected,
  scanning,
  connecting,
  discovering,
  connected,
}

class ParkSenseController extends ChangeNotifier {
  ParkSenseController({BleConnectionService? bleService})
      : _bleService = bleService ?? BleConnectionService() {
    _initStreams();
  }

  final BleConnectionService _bleService;

  StreamSubscription<AvailabilityState>? _availabilitySub;
  StreamSubscription<DiscoveredParkSenseDevice>? _scanSub;
  StreamSubscription<bool>? _deviceConnSub;
  StreamSubscription<Uint8List>? _telemetrySub;
  Timer? _scanTimer;
  Timer? _staleTimer;

  AvailabilityState _adapterState = AvailabilityState.unknown;
  BleUiConnectionState _connectionState = BleUiConnectionState.disconnected;
  final List<DiscoveredParkSenseDevice> _discoveredDevices = [];
  DiscoveredParkSenseDevice? _activeDevice;
  ParkingTelemetry? _latestTelemetry;
  ParkSenseDeviceInfo? _deviceInfo;
  ThresholdConfig? _thresholdConfig;
  String? _statusMessage;
  bool _hasPermissions = false;
  bool _isTelemetryStale = false;
  bool _manualDisconnectRequested = false;
  bool _showZoneColors = true;

  AvailabilityState get adapterState => _adapterState;
  BleUiConnectionState get connectionState => _connectionState;
  List<DiscoveredParkSenseDevice> get discoveredDevices =>
      List.unmodifiable(_discoveredDevices);
  DiscoveredParkSenseDevice? get activeDevice => _activeDevice;
  ParkingTelemetry? get latestTelemetry => _latestTelemetry;
  ParkSenseDeviceInfo? get deviceInfo => _deviceInfo;
  ThresholdConfig? get thresholdConfig => _thresholdConfig;
  String? get statusMessage => _statusMessage;
  bool get hasPermissions => _hasPermissions;
  bool get isTelemetryStale => _isTelemetryStale;
  bool get isConnected => _connectionState == BleUiConnectionState.connected;
  bool get isScanning => _connectionState == BleUiConnectionState.scanning;
  bool get showZoneColors => _showZoneColors;

  void setShowZoneColors(bool value) {
    if (_showZoneColors == value) return;
    _showZoneColors = value;
    notifyListeners();
  }

  void _initStreams() {
    _availabilitySub = _bleService.availabilityStream.listen((state) {
      _adapterState = state;
      if (state != AvailabilityState.poweredOn &&
          _connectionState != BleUiConnectionState.disconnected) {
        _handleUnexpectedDisconnect('Bluetooth is unavailable');
      }
      notifyListeners();
    });

    unawaited(_refreshInitialAvailability());

    _scanSub = _bleService.scanStream.listen((device) {
      final idx = _discoveredDevices.indexWhere(
        (d) => d.deviceId == device.deviceId,
      );
      if (idx >= 0) {
        _discoveredDevices[idx] = device;
      } else {
        _discoveredDevices.add(device);
      }
      notifyListeners();
    });
  }

  Future<void> _refreshInitialAvailability() async {
    try {
      _adapterState = await _bleService.getAvailabilityState();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> startScan() async {
    if (_connectionState == BleUiConnectionState.connecting ||
        _connectionState == BleUiConnectionState.discovering ||
        _connectionState == BleUiConnectionState.connected) {
      return;
    }

    _statusMessage = null;
    _hasPermissions = await _bleService.ensurePermissions();
    if (!_hasPermissions) {
      _statusMessage =
          'Bluetooth permissions are required to scan for ParkSense.';
      notifyListeners();
      return;
    }

    if (_adapterState == AvailabilityState.unsupported) {
      _statusMessage =
          'Web Bluetooth is unsupported in this browser or non-HTTPS context. Use Chrome on localhost.';
      notifyListeners();
      return;
    }

    if (_adapterState == AvailabilityState.poweredOff) {
      _statusMessage =
          'Bluetooth is disabled. Please enable Bluetooth and try again.';
      notifyListeners();
      return;
    }

    _discoveredDevices.clear();
    _connectionState = BleUiConnectionState.scanning;
    notifyListeners();

    _scanTimer?.cancel();
    _scanTimer = Timer(BleConstants.scanTimeout, () {
      if (_connectionState == BleUiConnectionState.scanning) {
        unawaited(stopScan());
        if (_discoveredDevices.isEmpty && _statusMessage == null) {
          _statusMessage =
              'No ParkSense device found. Ensure ESP32 is powered and advertising.';
          notifyListeners();
        }
      }
    });

    try {
      await _bleService.startScan();
      if (kIsWeb && _connectionState == BleUiConnectionState.scanning) {
        // On Web, startScan resolves after the user selects a device in Chrome's chooser.
        _scanTimer?.cancel();
        _connectionState = BleUiConnectionState.disconnected;
        notifyListeners();
      }
    } catch (e) {
      _scanTimer?.cancel();
      _connectionState = BleUiConnectionState.disconnected;
      _statusMessage = kIsWeb
          ? 'Browser Bluetooth selection cancelled or unavailable: $e'
          : 'Scan failed: $e';
      notifyListeners();
    }
  }

  Future<void> stopScan() async {
    _scanTimer?.cancel();
    await _bleService.stopScan();
    if (_connectionState == BleUiConnectionState.scanning) {
      _connectionState = BleUiConnectionState.disconnected;
      notifyListeners();
    }
  }

  Future<void> connectToDevice(DiscoveredParkSenseDevice target) async {
    // Prevent duplicate connection attempts.
    if (_connectionState == BleUiConnectionState.connecting ||
        _connectionState == BleUiConnectionState.discovering ||
        _connectionState == BleUiConnectionState.connected) {
      return;
    }

    _manualDisconnectRequested = false;
    _statusMessage = null;
    _latestTelemetry = null;
    _deviceInfo = null;
    _thresholdConfig = null;
    _isTelemetryStale = false;

    await stopScan();
    _activeDevice = target;
    _connectionState = BleUiConnectionState.connecting;
    notifyListeners();

    try {
      await _bleService.connect(target.deviceId);

      await _deviceConnSub?.cancel();
      _deviceConnSub = _bleService.connectionStream(target.deviceId).listen((connected) {
        if (!connected && !_manualDisconnectRequested) {
          _handleUnexpectedDisconnect('Connection lost with ${target.name}');
        }
      });

      _connectionState = BleUiConnectionState.discovering;
      notifyListeners();

      final discovered =
          await _bleService.discoverAndReadMetadata(target.deviceId);
      _deviceInfo = discovered.deviceInfo;
      _thresholdConfig = discovered.thresholdConfig;

      await _telemetrySub?.cancel();
      _telemetrySub = await _bleService.subscribeTelemetry(
        target.deviceId,
        _onTelemetryReceived,
        (err) {
          _statusMessage = 'Ignored invalid telemetry packet: $err';
          notifyListeners();
        },
      );

      _connectionState = BleUiConnectionState.connected;
      _resetStaleWatchdog();
      notifyListeners();
    } catch (e) {
      await _cleanupActiveConnection(target.deviceId);
      _connectionState = BleUiConnectionState.disconnected;
      _statusMessage = 'Connection failed: $e';
      notifyListeners();
    }
  }

  Future<void> reconnect() async {
    final target = _activeDevice;
    if (target == null) {
      await startScan();
      return;
    }
    await connectToDevice(target);
  }

  Future<void> disconnect() async {
    _manualDisconnectRequested = true;
    final deviceId = _activeDevice?.deviceId;
    await _cleanupActiveConnection(deviceId);
    if (deviceId != null) {
      try {
        await _bleService.disconnect(deviceId);
      } catch (_) {}
    }
    _connectionState = BleUiConnectionState.disconnected;
    _statusMessage = 'Disconnected from ParkSense.';
    notifyListeners();
  }

  void _onTelemetryReceived(ParkingTelemetry telemetry) {
    _latestTelemetry = telemetry;
    _isTelemetryStale = false;
    _statusMessage = null;
    _resetStaleWatchdog();
    notifyListeners();
  }

  void _resetStaleWatchdog() {
    _staleTimer?.cancel();
    _staleTimer = Timer(BleConstants.telemetryStaleTimeout, () {
      if (_connectionState == BleUiConnectionState.connected &&
          !_isTelemetryStale) {
        _isTelemetryStale = true;
        notifyListeners();
      }
    });
  }

  void _handleUnexpectedDisconnect(String reason) {
    unawaited(_cleanupActiveConnection(_activeDevice?.deviceId));
    _connectionState = BleUiConnectionState.disconnected;
    _statusMessage = reason;
    notifyListeners();
  }

  Future<void> _cleanupActiveConnection(String? deviceId) async {
    _staleTimer?.cancel();
    _staleTimer = null;
    if (deviceId != null) {
      await _bleService.unsubscribeTelemetry(deviceId);
    }
    await _telemetrySub?.cancel();
    _telemetrySub = null;
    await _deviceConnSub?.cancel();
    _deviceConnSub = null;
    _isTelemetryStale = false;
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _staleTimer?.cancel();
    _availabilitySub?.cancel();
    _scanSub?.cancel();
    _deviceConnSub?.cancel();
    _telemetrySub?.cancel();
    super.dispose();
  }
}
