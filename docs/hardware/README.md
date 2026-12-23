# Hardware Documentation — ParkSense

This document describes the hardware architecture for **ParkSense**, based on the verified **Experiment 14** reference (`priyansh902/ESP32_First_Project`, branch `exp14`).

To maintain accuracy, this document separates **confirmed information** from **recommended electrical practices** and **details requiring physical verification** on the target bench setup.

---

## 1. Confirmed Hardware Baseline

The following details are directly confirmed by the Experiment 14 source (`README.md`, `platformio.ini`, and `src/main.cpp`):

- **Microcontroller Board:** ESP32 Dev Module (`esp32dev`), `3.3 V` GPIO logic level.
- **Distance Sensor:** HC-SR04 ultrasonic distance sensor.
- **Visual Indicator:** External LED driven with 5 kHz, 8-bit hardware PWM (`0–255` duty cycle).
- **Audible Indicator:** Active buzzer driven through a **BC547** NPN transistor stage.

### Confirmed GPIO Mapping

Defined in `firmware/include/config.h`:

| Component / Signal | ESP32 Pin | Direction / Type | Notes |
| --- | --- | --- | --- |
| HC-SR04 `TRIG` | `GPIO 18` | `OUTPUT` (digital) | 10 µs trigger pulse |
| HC-SR04 `ECHO` | `GPIO 34` | `INPUT` (input-only) | `3.3 V` max input; no internal pull-up/down on GPIO 34 |
| LED Anode (PWM) | `GPIO 23` | `OUTPUT` (LEDC PWM) | 5 kHz, 8-bit resolution |
| Buzzer Driver (BC547 Base) | `GPIO 19` | `OUTPUT` (digital) | Controls BC547 NPN switch (`HIGH` / `LOW`) |

### Confirmed Parking-Zone Thresholds & Actuator Behavior

| Zone | Distance Condition | LED (`GPIO 23`) | Buzzer (`GPIO 19`) |
| --- | --- | --- | --- |
| **SAFE** | `> 50 cm` | `0` (OFF) | OFF |
| **CAUTION** | `> 30 cm` and `<= 50 cm` | `0` (OFF) | Slow beep (`500 ms` toggle interval) |
| **WARNING** | `> 15 cm` and `<= 30 cm` | Linearly mapped `1` (at `30 cm`) → `255` (at `15 cm`) | Fast beep (`150 ms` toggle interval) |
| **DANGER** | `<= 15 cm` | `255` (Full brightness) | Continuous ON |

---

## 2. Recommended Electrical Practices

The Experiment 14 reference explicitly notes the following circuit safety practices, without specifying exact component values:

### HC-SR04 `ECHO` Voltage Divider
- Standard HC-SR04 modules operate at `5 V` and output a `5 V` logic pulse on `ECHO`.
- Because ESP32 GPIOs (including input-only `GPIO 34`) are **`3.3 V` logic** and not 5 V-tolerant, a **resistive voltage divider** (or bidirectional/unidirectional level shifter) is required between HC-SR04 `ECHO` and `GPIO 34` to step `5 V` down to `~3.3 V`.

### LED Current-Limiting Resistor
- Connect the LED in series with a **current-limiting resistor** between `GPIO 23` and `GND` (assuming common-cathode / active-high PWM drive, as confirmed by `0` = OFF and `255` = full brightness in Experiment 14).
- Never connect an LED directly to an ESP32 GPIO pin without a series resistor.

### Active Buzzer & BC547 NPN Transistor Driver
- Drive the active buzzer through a **BC547** NPN transistor rather than sinking/sourcing buzzer current directly from `GPIO 19`.
- **Base:** Connect `GPIO 19` to the BC547 base through a **base current-limiting resistor**.
- **Emitter:** Connect to common `GND`.
- **Collector:** Connect to the buzzer negative terminal (`-`), with the buzzer positive terminal (`+`) connected to the buzzer supply rail.

### Power & Grounding Considerations
- **Common Ground:** Ensure the ESP32 `GND`, HC-SR04 `GND`, LED cathode return, and BC547 emitter / buzzer ground share a solid common ground reference.
- **5 V Supply for HC-SR04:** Standard HC-SR04 modules typically require a `5 V` supply (e.g., ESP32 `VIN` when powered via USB). Verify whether the specific module on hand is a standard `5 V` HC-SR04 or a `3.3 V`-compatible variant (e.g., HC-SR04P).
- **Supply Decoupling:** Keep ultrasonic and buzzer wiring short to minimize switching noise on the `5 V` / `3.3 V` rails.

---

## 3. Details Requiring Physical Verification

The following items are **not specified** in the original Experiment 14 repository and must be verified against the physical breadboard/PCB before finalizing hardware documentation:

1. **Exact Resistor Values:**
   - `ECHO` voltage-divider resistor values ($R_1$, $R_2$)
   - LED series current-limiting resistor value
   - BC547 base resistor value
2. **Power Rail Assignments:**
   - Exact supply voltage used for HC-SR04 `VCC` (`5 V VIN` vs `3.3 V`)
   - Exact supply voltage used for the active buzzer (`5 V` vs `3.3 V`) and buzzer current draw
3. **HC-SR04 Module Variant:**
   - Confirm whether the physical sensor is a `5 V`-only HC-SR04 or a wide-voltage (`3.3 V–5 V`) HC-SR04P.
4. **Firmware Tuning Constants (`[NEEDS_HW_VALIDATION]` in `config.h`):**
   - `SAMPLE_INTERVAL_MS` (`100 ms`), `MEDIAN_SAMPLE_COUNT` (`3`), `HYSTERESIS_CM` (`2.0 cm`), `MAX_CONSECUTIVE_ERRORS` (`5`), and `SERIAL_LOG_INTERVAL_MS` (`250 ms`).
