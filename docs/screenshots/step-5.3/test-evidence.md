# ParkSense — Step 5.3 Test Evidence & Diagnostics

## 1. Environment
- **OS:** Windows 11 (`AMD64`)
- **Chrome:** `159.0.8154.113`
- **Flutter:** `3.44.6` (`stable`)
- **Dart:** `3.12.2`
- **BLE Package:** `universal_ble 3.5.1` (BSD 3-Clause)
- **Browser Automation:** `@playwright/test 1.52.0` (`Node.js v24.17.0`, `channel: 'chrome'`, `1440x1000`)

---

## 2. Automated Browser Verification (`http://localhost:7357`)
- `application-launch.spec.ts`: **PASSED** (`9.4s`) — Verified `ParkSense` title, `window.isSecureContext === true`, `navigator.bluetooth` available, 0 console errors, 0 page errors.
- `connection-screen.spec.ts`: **PASSED** (`6.9s`) — Rendered connection screen without fake devices and captured `01-connection-screen.png`, 0 console errors, 0 page errors.

---

## 3. Live Chrome Web BLE Verification (Real ESP32 Hardware)
- **Server URL:** `http://localhost:7357` (secure localhost context)
- **Discovery & Connection:** **PASSED** — User selected `ParkSense` in Chrome's Web Bluetooth chooser; connected cleanly (`Connected (ParkSense)`).
- **GATT Service & Characteristics:** **PASSED** — Discovered `7a4b0001-...`, subscribed to `Parking Telemetry` (`7a4b0002-...`), and read `Device Information` (`7a4b0003-...`) and `Threshold Configuration` (`7a4b0004-...`).
- **Observed Live Telemetry (`05-safe-zone.png`):**
  - **Zone:** `SAFE` (`Clear of obstacles`)
  - **Distance:** `88.8 cm`
  - **Sensor Validity:** `Valid`
  - **Sequence:** `#29996`
  - **Payload Format:** `JSON` (Chrome negotiated MTU cleanly)
  - **ESP32 Uptime:** `2999.9 s`
  - **Device Info:** Firmware `0.4.2`, Protocol `v1`, Hardware `esp32dev`, Sensor `HC-SR04`
  - **Thresholds (Read-Only):** `Safe > 50 | Warn 30 | Danger 15 cm`

---

## 4. Visual Evidence Inventory
| Filename | Condition | Observed Values | Status |
| --- | --- | --- | --- |
| `01-connection-screen.png` | Before connection (Playwright) | `Bluetooth: Enabled`, `Disconnected` | **Verified** |
| `05-safe-zone.png` | Live Chrome Web BLE (Real ESP32) | `SAFE`, `88.8 cm`, `Seq #29996`, `JSON`, `2999.9 s` | **Verified** |
| `02-ble-device-discovery.png`, `03-ble-connected.png`, `04-gatt-discovery.png` | Browser chooser & initial connect | — | **Pending** separate capture |
| `06-caution-zone.png`, `07-warning-zone.png`, `08-danger-zone.png` | Physical obstacle movement | — | **Pending** separate capture |
| `09-device-information.png` | Device Info card (also visible in `05-safe-zone.png`) | `0.4.2`, `v1`, `esp32dev`, `HC-SR04` | **Verified in `05-safe-zone.png`** |
| `10-disconnection.png`, `11-reconnection.png` | Disconnect / reconnect cycle | — | **Pending** separate capture |
