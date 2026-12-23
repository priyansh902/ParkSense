import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parksense_app/ble/ble_connection_service.dart';
import 'package:parksense_app/main.dart';
import 'package:parksense_app/models/device_info.dart';
import 'package:parksense_app/models/parking_telemetry.dart';
import 'package:parksense_app/models/parking_zone.dart';
import 'package:parksense_app/state/parksense_controller.dart';
import 'package:parksense_app/theme/parksense_colors.dart';
import 'package:parksense_app/theme/parksense_theme.dart';
import 'package:parksense_app/widgets/device_information_card.dart';
import 'package:parksense_app/widgets/parking_distance_gauge.dart';
import 'package:parksense_app/widgets/parking_zone_badge.dart';
import 'package:universal_ble/universal_ble.dart';

class _StubBleService extends BleConnectionService {
  @override
  Stream<AvailabilityState> get availabilityStream =>
      Stream.value(AvailabilityState.poweredOn);

  @override
  Future<AvailabilityState> getAvailabilityState() async =>
      AvailabilityState.poweredOn;

  @override
  Stream<DiscoveredParkSenseDevice> get scanStream => const Stream.empty();
}

void main() {
  group('ParkSense UI Redesign Widget Tests', () {
    testWidgets('1. renders ParkingZoneBadge for all five zones',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ParkSenseTheme.darkTheme,
          home: const Scaffold(
            body: Column(
              children: [
                ParkingZoneBadge(zone: ParkingZone.safe),
                ParkingZoneBadge(zone: ParkingZone.caution),
                ParkingZoneBadge(zone: ParkingZone.warning),
                ParkingZoneBadge(zone: ParkingZone.danger),
                ParkingZoneBadge(zone: ParkingZone.sensorError),
              ],
            ),
          ),
        ),
      );

      expect(find.text('SAFE'), findsOneWidget);
      expect(find.text('CAUTION'), findsOneWidget);
      expect(find.text('WARNING'), findsOneWidget);
      expect(find.text('DANGER'), findsOneWidget);
      expect(find.text('SENSOR_ERROR'), findsOneWidget);
    });

    testWidgets('2. gauge displays valid live telemetry distance and zone',
        (WidgetTester tester) async {
      final telemetry = ParkingTelemetry(
        protocolVersion: 1,
        distanceCm: 88.8,
        zone: ParkingZone.safe,
        isValid: true,
        isSensorError: false,
        consecutiveErrors: 0,
        sequence: 29996,
        uptimeMs: 2999900,
        receivedAt: DateTime.now(),
        isBinaryFormat: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ParkSenseTheme.darkTheme,
          home: Scaffold(
            body: ParkingDistanceGauge(
              isConnected: true,
              isStale: false,
              telemetry: telemetry,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SAFE'), findsOneWidget);
      expect(find.text('Clear of obstacles.'), findsOneWidget);
      expect(find.textContaining('88.8'), findsOneWidget);
    });

    testWidgets('3. gauge hides distance when reading is invalid',
        (WidgetTester tester) async {
      final invalidTelemetry = ParkingTelemetry(
        protocolVersion: 1,
        distanceCm: null,
        zone: ParkingZone.caution,
        isValid: false,
        isSensorError: false,
        consecutiveErrors: 2,
        sequence: 10,
        uptimeMs: 5000,
        receivedAt: DateTime.now(),
        isBinaryFormat: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ParkSenseTheme.darkTheme,
          home: Scaffold(
            body: ParkingDistanceGauge(
              isConnected: true,
              isStale: false,
              telemetry: invalidTelemetry,
            ),
          ),
        ),
      );

      expect(find.text('Unavailable'), findsOneWidget);
      expect(
        find.text('Invalid sensor measurement — waiting for valid echo.'),
        findsOneWidget,
      );
    });

    testWidgets('4. gauge displays SENSOR_ERROR clearly',
        (WidgetTester tester) async {
      final errTelemetry = ParkingTelemetry(
        protocolVersion: 1,
        distanceCm: null,
        zone: ParkingZone.sensorError,
        isValid: false,
        isSensorError: true,
        consecutiveErrors: 5,
        sequence: 15,
        uptimeMs: 7000,
        receivedAt: DateTime.now(),
        isBinaryFormat: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ParkSenseTheme.darkTheme,
          home: Scaffold(
            body: ParkingDistanceGauge(
              isConnected: true,
              isStale: false,
              telemetry: errTelemetry,
            ),
          ),
        ),
      );

      expect(find.text('Sensor Error'), findsOneWidget);
      expect(find.text('SENSOR_ERROR'), findsOneWidget);
      expect(find.text('Sensor reading unavailable.'), findsOneWidget);
    });

    testWidgets('5. gauge displays disconnected and stale states without old distance',
        (WidgetTester tester) async {
      final oldTelemetry = ParkingTelemetry(
        protocolVersion: 1,
        distanceCm: 42.0,
        zone: ParkingZone.caution,
        isValid: true,
        isSensorError: false,
        consecutiveErrors: 0,
        sequence: 20,
        uptimeMs: 9000,
        receivedAt: DateTime.now().subtract(const Duration(seconds: 10)),
        isBinaryFormat: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ParkSenseTheme.darkTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ParkingDistanceGauge(
                    isConnected: false,
                    isStale: false,
                    telemetry: oldTelemetry,
                  ),
                  ParkingDistanceGauge(
                    isConnected: true,
                    isStale: true,
                    telemetry: oldTelemetry,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Offline'), findsOneWidget);
      expect(find.text('DISCONNECTED'), findsOneWidget);
      expect(find.text('Stale'), findsOneWidget);
      expect(find.text('DATA STALE'), findsOneWidget);
      expect(find.textContaining('42.0'), findsNothing);
    });

    testWidgets('6. DeviceInformationCard renders metadata and read-only thresholds',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ParkSenseTheme.darkTheme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: DeviceInformationCard(
                deviceInfo: ParkSenseDeviceInfo(
                  protocolVersion: 1,
                  firmwareVersion: '0.4.2',
                  hardwareTarget: 'esp32dev',
                  sensorModel: 'HC-SR04',
                ),
                thresholdConfig: ThresholdConfig(
                  protocolVersion: 1,
                  safeCm: 50.0,
                  warningCm: 30.0,
                  dangerCm: 15.0,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('0.4.2'), findsOneWidget);
      expect(find.text('v1'), findsOneWidget);
      expect(find.text('esp32dev'), findsOneWidget);
      expect(find.text('HC-SR04'), findsOneWidget);
      expect(find.text('Thresholds (Read-Only)'), findsOneWidget);
    });

    testWidgets('7. responsive navigation switches between mobile bar and desktop rail',
        (WidgetTester tester) async {
      final controller = ParkSenseController(bleService: _StubBleService());
      addTearDown(controller.dispose);

      // Mobile viewport (393x852)
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(ParkSenseApp(controller: controller));
      await tester.pump();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Switch to Settings tab and toggle zone color preference
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Bluetooth Connection'), findsOneWidget);
      expect(controller.showZoneColors, isTrue);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(controller.showZoneColors, isFalse);

      // Desktop viewport (1280x800)
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('8. dark automotive theme uses expected background color',
        (WidgetTester tester) async {
      final theme = ParkSenseTheme.darkTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, ParkSenseColors.background);
      expect(theme.colorScheme.primary, ParkSenseColors.primary);
    });
  });
}
