# Mobile Application Documentation — ParkSense

The Flutter application lives in [`mobile/parksense_app/`](../../mobile/parksense_app/) and targets **Android** and **Chrome Web** using a shared codebase.

## Architecture
- **BLE Layer (`lib/ble/`):** `universal_ble 3.5.1` (BSD 3-Clause) wrapper (`BleConnectionService`), GATT constants (`BleConstants`), and `TelemetryDecoder` supporting both UTF-8 JSON and the 14-byte little-endian binary fallback.
- **Models (`lib/models/`):** `ParkingZone` (`0..4`), `ParkingTelemetry`, `ParkSenseDeviceInfo`, `ThresholdConfig`.
- **State (`lib/state/`):** `ParkSenseController` (`ChangeNotifier`) with single-client connection lifecycle, duplicate-connect prevention, 3-second stale-telemetry watchdog, and `showZoneColors` preference.
- **Design System (`lib/theme/`):** Dark automotive palette (`#06131F` background, `#0C2030` surface, `#20DCC0` primary, semantic zone colors) and Material 3 theme.
- **UI (`lib/ui/`, `lib/widgets/`):** `DashboardScreen`, `DeviceDetailsScreen`, `SettingsScreen`, `ResponsiveNavigation` (`NavigationBar` on mobile `< 840 px`, `NavigationRail` on desktop `>= 840 px`), and `ParkingDistanceGauge`.

## Commands (from `mobile/parksense_app/`)
```bash
flutter pub get
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```
