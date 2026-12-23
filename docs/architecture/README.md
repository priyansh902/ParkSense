# System Architecture Documentation — ParkSense

## 1. High-Level Data Flow

```text
HC-SR04 (TRIG GPIO 18 / ECHO GPIO 34)
   │
   ▼
ESP32 Firmware (UltrasonicSensor → SensorProcessor → ParkingZoneEvaluator)
   ├──► Local Alerts (AlertController: LED GPIO 23 PWM + Buzzer GPIO 19 via BC547)
   └──► BLE GATT (BleTelemetryService via NimBLE-Arduino 2.6.1)
           │
           ▼
     Mobile Client (Android / Flutter — future phase)
```

- **Local Safety Independence:** `AlertController` operates directly from `ParkingZoneEvaluator` regardless of whether a BLE client is connected.
- **BLE Responsibility:** Streams real-time telemetry (~10 Hz + immediate zone/error/recovery transitions) using `TelemetryFormatter`.

---

## 2. BLE GATT Specification

- **Advertising Name:** `ParkSense`
- **Connection Policy:** Single active client. Advertising stops on connect and restarts immediately on disconnect.
- **Library:** `h2zero/NimBLE-Arduino @ 2.6.1` (`[env:esp32dev]` only).

| Entity | UUID | Properties | Payload |
| --- | --- | --- | --- |
| **ParkSense Service** | `7a4b0001-6f3c-4d8e-9b2a-1e5f8c3d0000` | Primary | — |
| **Parking Telemetry** | `7a4b0002-6f3c-4d8e-9b2a-1e5f8c3d0000` | `READ`, `NOTIFY` | Versioned JSON (or 14-byte binary fallback) |
| **Device Information** | `7a4b0003-6f3c-4d8e-9b2a-1e5f8c3d0000` | `READ` | `{"v":1,"fw":"0.4.2","hw":"esp32dev","sensor":"HC-SR04"}` |
| **Threshold Config** | `7a4b0004-6f3c-4d8e-9b2a-1e5f8c3d0000` | `READ` (read-only) | `{"v":1,"safe":50.0,"warn":30.0,"danger":15.0}` |

---

## 3. Telemetry Protocol & MTU Fallback

### Primary Format: Compact UTF-8 JSON (when `ATT MTU - 3 >= jsonLen`)
```json
{"v":1,"d":24.5,"z":2,"ok":1,"err":0,"seq":42,"ms":12340}
```
- `v`: Protocol version (`1`)
- `d`: Distance in cm (1 decimal), or `null` when `ok == 0` (never emits stale distance)
- `z`: Zone (`0=SAFE`, `1=CAUTION`, `2=WARNING`, `3=DANGER`, `4=SENSOR_ERROR`)
- `ok`: `1` for fresh valid measurement, `0` for invalid/error
- `err`: Consecutive error count (`0..255`)
- `seq`: Monotonic sequence number
- `ms`: ESP32 `millis()` uptime

### Fallback Format: 14-Byte Little-Endian Binary (when at default 23-byte ATT MTU)
| Byte Offset | Type | Field | Notes |
| --- | --- | --- | --- |
| `0` | `uint8_t` | `protocolVersion` | `1` |
| `1` | `uint8_t` | `flags` | Bit 0: `ok`; Bit 1: `sensorError` |
| `2` | `uint8_t` | `zone` | `0..4` |
| `3` | `uint8_t` | `consecutiveErrors` | `0..255` |
| `4..5` | `int16_t` | `distanceTenthsCm` | `0.1 cm` units, or `-1` (`0xFFFF`) when `ok == 0` |
| `6..9` | `uint32_t` | `sequence` | Little-endian |
| `10..13` | `uint32_t` | `uptimeMs` | Little-endian |

---

## 4. Security Baseline

- Telemetry and Device Information are read-only (`READ` / `NOTIFY`).
- Threshold Configuration is `READ`-only in this milestone; authenticated pairing/bonding and NVS (`Preferences`) persistence are required before enabling configuration writes.
- Custom 128-bit UUIDs are for namespace isolation only and do not provide cryptographic security.
