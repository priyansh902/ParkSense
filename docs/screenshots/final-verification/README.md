# Final Verification Evidence — ParkSense v1.0

This directory contains the final live Chrome Web BLE verification screenshots captured against the physical ParkSense ESP32 + HC-SR04 hardware using the redesigned automotive UI (`Binary (14B)` telemetry):

## Verified Live Hardware Captures
| Filename | Screen / State | Observed Values |
| --- | --- | --- |
| [`01-safe-zone-live.png`](./01-safe-zone-live.png) | Dashboard (`SAFE`) | `140.0 cm`, `Valid`, `Seq #9448`, `945.1 s`, `Binary (14B)` |
| [`02-warning-zone-live.png`](./02-warning-zone-live.png) | Dashboard (`WARNING`) | `25.0 cm`, `Valid`, `Seq #9699`, `970.2 s`, `Binary (14B)` |
| [`03-danger-zone-live.png`](./03-danger-zone-live.png) | Dashboard (`DANGER`) | `9.1 cm`, `Valid`, `Seq #9615`, `961.8 s`, `Binary (14B)` |
| [`04-device-details-live.png`](./04-device-details-live.png) | Device Details (`Devices`) | Firmware `0.4.2`, Protocol `v1`, `esp32dev`, `HC-SR04`, `Seq #9792`, `979.5 s` |
| [`05-settings-connected-live.png`](./05-settings-connected-live.png) | Settings (`Connected`) | `Connected (ParkSense)`, Adapter `Enabled`, `1.0.0+1`, `universal_ble 3.5.1` |

## Additional Existing Evidence
- [`../step-5.3/`](../step-5.3/) — Initial Chrome Web BLE verification (`01-connection-screen.png`, `05-safe-zone.png` with `JSON` format).
- [`../ui-redesign/`](../ui-redesign/) — Playwright desktop & mobile UI QA captures (`01-dashboard-desktop.png`, `02-dashboard-mobile.png`, `08-disconnected.png`, `09-device-details.png`, `10-settings.png`).

## Remaining Uncaptured / Pending Items
- Live screenshot captures for `CAUTION`, `SENSOR_ERROR`, and `Disconnect`/`Reconnect` transitions.
- Physical Android phone APK install and live BLE test.
