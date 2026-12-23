# Firmware Documentation — ParkSense

This document describes the modular ESP32 firmware architecture for **ParkSense** (Step 3: local sensing and alerts, prior to BLE GATT integration).

---

## 1. Module Responsibilities

| Module | Files | Responsibility |
| --- | --- | --- |
| **Configuration** | [config.h](../../firmware/include/config.h) | Centralizes all GPIO pins, sensor parameters, thresholds, hysteresis, filter size, PWM settings, and logging intervals under `ParkSense::Config`. |
| **Ultrasonic Driver** | [UltrasonicSensor.h](../../firmware/src/UltrasonicSensor.h), [UltrasonicSensor.cpp](../../firmware/src/UltrasonicSensor.cpp) | Drives HC-SR04 `TRIG` (`GPIO 18`), measures `ECHO` (`GPIO 34`, input-only) with `pulseIn()` timeout, and delegates filtering/recovery to `SensorProcessor`. |
| **Signal & Recovery** | [SensorProcessor.h](../../firmware/src/SensorProcessor.h), [SensorProcessor.cpp](../../firmware/src/SensorProcessor.cpp) | Hardware-independent median filter (`MEDIAN_SAMPLE_COUNT = 3`) and `SENSOR_ERROR` fault/recovery state machine (`MAX_CONSECUTIVE_ERRORS = 5`, `MIN_RECOVERY_SAMPLES = 3`). |
| **Telemetry Formatter** | [TelemetryFormatter.h](../../firmware/src/TelemetryFormatter.h), [TelemetryFormatter.cpp](../../firmware/src/TelemetryFormatter.cpp) | Hardware-independent JSON and 14-byte little-endian binary telemetry serializer with monotonic sequence tracking. |
| **BLE GATT Service** | [BleTelemetryService.h](../../firmware/src/BleTelemetryService.h), [BleTelemetryService.cpp](../../firmware/src/BleTelemetryService.cpp) | NimBLE-Arduino 2.6.1 GATT server (`ParkSense`), single-client advertising lifecycle, MTU-adaptive notifications. |
| **Zone State Machine** | [ParkingZoneEvaluator.h](../../firmware/src/ParkingZoneEvaluator.h), [ParkingZoneEvaluator.cpp](../../firmware/src/ParkingZoneEvaluator.cpp) | Converts distance and error state into `ParkingZone` (`SAFE`, `CAUTION`, `WARNING`, `DANGER`, `SENSOR_ERROR`) with boundary hysteresis. |
| **Actuator Controller** | [AlertController.h](../../firmware/src/AlertController.h), [AlertController.cpp](../../firmware/src/AlertController.cpp) | Drives the PWM LED (`GPIO 23`) and BC547 active buzzer (`GPIO 19`) using non-blocking `millis()` timing. |
| **Application Entry** | [main.cpp](../../firmware/src/main.cpp) | Initializes Serial, sensor, and actuators; schedules periodic sampling and Serial logging via `millis()`. |

---

## 2. Firmware Execution Flow

1. `setup()` initializes Serial (`115200` baud), `UltrasonicSensor::begin()`, and `AlertController::begin()`.
2. `loop()` checks `millis()` using unsigned rollover-safe subtraction (`static_cast<uint32_t>(nowMs - lastSampleMs) >= SAMPLE_INTERVAL_MS`):
   - Every `100 ms` (`SAMPLE_INTERVAL_MS`), `sensor.read()` triggers the HC-SR04 and updates `latestMeasurement`.
   - `zoneEvaluator.evaluate()` computes the current `ParkingZone`.
   - Any zone transition is logged immediately over Serial.
3. On every `loop()` pass, `alertController.update(currentZone, latestMeasurement.distanceCm, nowMs)` updates the LED PWM duty cycle and non-blocking buzzer state.
4. Periodic status logs are throttled to `SERIAL_LOG_INTERVAL_MS` (`250 ms`) when no zone transition occurred.

---

## 3. Parking-Zone State Machine & Hysteresis

`ParkingZoneEvaluator` implements asymmetric entry/exit thresholds using `HYSTERESIS_CM` (`2.0 cm`):

| Transition Direction | Zone Boundary | Threshold |
| --- | --- | --- |
| **Approaching** (entering closer zone) | `SAFE` → `CAUTION` | `<= 50.0 cm` |
| **Approaching** (entering closer zone) | `CAUTION` → `WARNING` | `<= 30.0 cm` |
| **Approaching** (entering closer zone) | `WARNING` → `DANGER` | `<= 15.0 cm` |
| **Moving Away** (exiting closer zone) | `DANGER` → `WARNING` | `> 17.0 cm` (`15.0 + 2.0`) |
| **Moving Away** (exiting closer zone) | `WARNING` → `CAUTION` | `> 32.0 cm` (`30.0 + 2.0`) |
| **Moving Away** (exiting closer zone) | `CAUTION` → `SAFE` | `> 52.0 cm` (`50.0 + 2.0`) |

- **Multi-zone jumps** (e.g., `DANGER` straight to `40 cm`) resolve directly to the appropriate zone (`CAUTION`).
- **Boundary jitter** (e.g., `29.9 cm` ↔ `31.0 cm`) stays in `WARNING` rather than oscillating.

---

## 4. Sensor Filtering, Failure Handling & Recovery

- **Valid-Only Median Window:** `UltrasonicSensor` maintains a circular buffer of size `MEDIAN_SAMPLE_COUNT` (`3`). Only valid, in-range readings (`2.0 cm` to `400.0 cm`) are inserted. Timeouts (`duration == 0`) and out-of-range readings are **never** inserted into the filter and **never** return stale filtered values.
- **Transient Missed Echoes:** When a single read times out (`valid == false`, `sensorError == false`), `ParkingZoneEvaluator` preserves the current zone rather than falsely switching to `SAFE`.
- **Confirmed Sensor Fault (`SENSOR_ERROR`):** After `MAX_CONSECUTIVE_ERRORS` (`5`) consecutive invalid reads, `inErrorState_` becomes `true`, `recoveryValidCount_` is reset to `0`, and `resetFilter()` clears all stale pre-fault samples. `ParkingZoneEvaluator` transitions to `SENSOR_ERROR` (overriding all normal zones).
- **Three-Sample Recovery Requirement:** While in `SENSOR_ERROR`, `UltrasonicSensor` requires `MIN_RECOVERY_SAMPLES` (`3`) **consecutive** valid, in-range readings before exiting `SENSOR_ERROR`:
  - Valid readings 1 and 2 are pushed into the median filter buffer, but `read()` continues returning `valid = false`, `sensorError = true`, and `distanceCm = -1.0f` so normal zone evaluation is not triggered prematurely.
  - If an invalid reading occurs during recovery, `recoveryValidCount_` resets to `0` and `resetFilter()` discards the partial recovery samples.
  - On the 3rd consecutive valid reading, `inErrorState_` clears, `consecutiveErrors_` resets to `0`, and `read()` returns `valid = true` with the 3-sample median-filtered distance. `ParkingZoneEvaluator` then reclassifies using nominal thresholds.

---

## 5. LED & Buzzer Behavior

| Zone | LED (`GPIO 23`, 5 kHz 8-bit PWM) | Active Buzzer (`GPIO 19` via BC547) |
| --- | --- | --- |
| `SAFE` | `0` (OFF) | OFF |
| `CAUTION` | `0` (OFF) | Slow intermittent beep (`500 ms` toggle) |
| `WARNING` | Linearly mapped `1` (`30 cm`) → `255` (`15 cm`), clamped to `[1, 255]` | Fast intermittent beep (`150 ms` toggle) |
| `DANGER` | `255` (Full brightness) | Continuous ON |
| `SENSOR_ERROR` | Synchronized fault blink (`255` / `0` every `1000 ms`) | Synchronized fault beep (`ON` / `OFF` every `1000 ms`) |

On any zone transition, `AlertController` resets its toggle timer and output phase so transitions are immediate and free of stale timing.

---

## 6. Timing & Remaining Blocking Behavior

- `delay(50)` from Experiment 14 has been **removed**. All scheduling and actuator toggling use `millis()` with unsigned elapsed-time subtraction (`nowMs - lastMs >= intervalMs`), which is rollover-safe across the ~49.7-day `uint32_t` wraparound.
- **Remaining Blocking Call:** `UltrasonicSensor::measureRawDistanceCm()` still uses Arduino `pulseIn(ECHO_PIN, HIGH, 30000)`. When no echo returns, `pulseIn()` blocks for up to **`30 ms` (`ECHO_TIMEOUT_US`)** per `100 ms` sample cycle.
- **Future BLE Migration:** Because `pulseIn()` is isolated inside `UltrasonicSensor::measureRawDistanceCm()`, it can be replaced in a later phase with a non-blocking hardware timer / `RMT` / GPIO interrupt echo capture without changing `ParkingZoneEvaluator`, `AlertController`, or `main.cpp` interfaces.

---

## 7. Native Testing, Build & Upload Instructions

### Host-Testable vs. Hardware-Dependent Modules
- **Host-testable (`env:native`):** `ParkingZoneEvaluator`, `SensorProcessor`, and `TelemetryFormatter` (pure C++, zero `<Arduino.h>` dependencies).
- **ESP32 hardware-dependent (`env:esp32dev`):** `UltrasonicSensor` (`pulseIn` / GPIO), `AlertController` (`ledcAttach` / `ledcWrite` / GPIO), `BleTelemetryService` (`NimBLEDevice`), and `main.cpp`.

### Windows Native Toolchain Setup
1. **MSYS2 + UCRT64 GCC:** Installed via `winget install --id MSYS2.MSYS2` and `pacman -S mingw-w64-ucrt-x86_64-gcc` (`gcc.exe` / `g++.exe` `16.2.0` in `C:\msys64\ucrt64\bin` on User `PATH`).
2. **PlatformIO Native Platform:** Installed via `pio pkg install -p native` (`native @ 1.2.1`, Unity `2.6.1`).
3. **Environment Isolation:** `env:native` in [platformio.ini](../../firmware/platformio.ini) uses `build_src_filter = -<*> +<ParkingZoneEvaluator.cpp> +<SensorProcessor.cpp> +<TelemetryFormatter.cpp>` and `test_filter = test_native_logic`, keeping hardware-dependent files excluded from host builds.

### Test Coverage (`test_native_logic`, 37 Unity Tests)
- **ParkingZoneEvaluator (16 tests):** Zone classifications (`SAFE`, `CAUTION`, `WARNING`, `DANGER`), exact boundaries (`50`, `30`, `15` cm), approach/retreat hysteresis, boundary jitter, direct multi-zone transitions, invalid sample preservation, `SENSOR_ERROR` override, and recovery.
- **SensorProcessor (14 tests):** Normal filtering, 1st–4th invalid readings, 5th invalid reading entering `SENSOR_ERROR`, 1st and 2nd valid readings staying in `SENSOR_ERROR`, 3rd consecutive valid reading recovering, invalid reading during recovery resetting the counter, stale pre-error sample isolation, error counter reset, and recovery median calculation.
- **TelemetryFormatter (7 test functions):** JSON serialization, 14-byte binary serialization, protocol version, all 5 zone encodings, `ok=0` & `d=null` on invalid/stale measurements, `SENSOR_ERROR` flags, and sequence/uptime formatting.

### Verification Status
- **Automated native tests (`pio test -e native -v`):** Passed (`37/37`).
- **ESP32 build (`pio run -e esp32dev`):** Passed (`NimBLE-Arduino @ 2.6.1`, RAM `11.4%`, Flash `46.9%`).
- **Physical ESP32 BLE & Android nRF Connect verification:** Pending upload and live phone testing.

### Commands (from `firmware/`)

```bash
# Run host-based native unit tests (30 cases)
pio test -e native

# Build ESP32 production firmware
pio run -e esp32dev

# Upload firmware to connected ESP32 (when hardware is attached)
pio run -e esp32dev --target upload

# Open Serial Monitor at 115200 baud
pio device monitor -b 115200
```

### Known Limitations
- `UltrasonicSensor` (`pulseIn`), `AlertController` (`ledcAttach`/`ledcWrite`), and `main.cpp` are verified by compilation (`pio run -e esp32dev`) and still require physical ESP32 bench testing.
