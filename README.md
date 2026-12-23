# ParkSense

**Smart Parking Assistance System** — An IoT parking assistance solution combining an ESP32 microcontroller, an HC-SR04 ultrasonic distance sensor, Bluetooth Low Energy (BLE) communication, a Flutter mobile application, and optional Firebase cloud-backed services.

---

## Project Objectives

- Measure real-time obstacle proximity accurately using an HC-SR04 ultrasonic sensor connected to an ESP32.
- Transmit distance telemetry reliably and with low latency over **Bluetooth Low Energy (BLE GATT)** to a mobile device.
- Provide a clean, responsive Flutter mobile application with real-time distance readouts, parking safety status indicators, and audio/visual alerts.
- Persist parking session summaries and user preferences in Firebase where cloud-backed functionality is appropriate.
- Maintain a modular, well-documented, and portfolio-ready codebase across embedded firmware and mobile software.

---

## Hardware Requirements

- **Microcontroller:** ESP32 Dev Module
- **Distance Sensor:** HC-SR04 Ultrasonic Sensor
- **Supporting Components:** Breadboard, jumper wires, USB data cable, and appropriate logic-level shifting / voltage divider resistors for the HC-SR04 `ECHO` pin (5V to 3.3V)
- **Mobile Device:** Android smartphone with Bluetooth Low Energy (BLE) support

---

## Software Requirements

- **Firmware Toolchain:** [PlatformIO](https://platformio.org/) (Core / IDE) with `espressif32` platform and Arduino framework
- **Mobile SDK:** [Flutter](https://flutter.dev/) & Dart (null-safe) with Android SDK
- **Version Control:** Git
- **Cloud Services (Future Phase):** Firebase (project configuration deferred to a later phase)

---

## Technology Stack

| Layer | Technology |
| --- | --- |
| Embedded Hardware | ESP32 Dev Module, HC-SR04 Ultrasonic Sensor |
| Firmware | C++ (Arduino Framework), PlatformIO |
| Wireless Transport | Bluetooth Low Energy (BLE GATT) |
| Mobile Application | Flutter, Dart (Material 3) |
| Cloud Backend (Planned) | Firebase (Authentication, Cloud Firestore) |
| Version Control | Git & GitHub |

---

## High-Level System Architecture & Data Flow

**ParkSense** separates real-time telemetry from cloud persistence:

- **BLE GATT** is responsible for **all real-time communication** between the ESP32 and the Flutter mobile application (low-latency distance updates and immediate parking safety feedback).
- **Firebase** will be used **only for appropriate cloud-backed features** (such as saving completed parking session history and syncing user settings), never in the real-time sensor-to-UI critical path.

```text
HC-SR04
   |
   v
ESP32
   |
   v
BLE GATT
   |
   v
Flutter Mobile Application
   |
   +---- Real-time distance display
   +---- Parking safety status
   +---- Audio/visual alerts
   +---- Session history
   |
   v
Firebase (cloud-backed features)
```

---

## Repository Structure

```text
ParkSense/
├── .github/
│   └── workflows/          # CI/CD workflows (planned)
├── backend/
│   └── firebase/           # Firebase integration docs & future config
├── docs/
│   ├── architecture/       # System architecture & BLE GATT specs
│   ├── firmware/           # ESP32 firmware documentation
│   ├── hardware/           # Wiring diagrams, BOM & pinout notes
│   ├── mobile/             # Flutter app architecture & UI docs
│   └── screenshots/        # Hardware & app media
├── firmware/
│   ├── include/            # Project header files
│   ├── lib/                # Private firmware libraries
│   ├── src/                # Firmware source code (main.cpp)
│   ├── test/               # Firmware unit tests
│   └── platformio.ini      # PlatformIO configuration
├── mobile/
│   └── parksense_app/      # Flutter Android application
├── .gitignore
├── LICENSE
└── README.md
```

---

## Development Roadmap

- [x] **Phase 1: Repository & Project Architecture** — Directory structure, Git initialization, minimal PlatformIO firmware, minimal Material 3 Flutter app, and documentation.
- [ ] **Phase 2: Hardware Wiring & Ultrasonic Sensing** — Verified ESP32/HC-SR04 pinout, distance measurement driver, and filtering.
- [ ] **Phase 3: BLE GATT Service** — ESP32 BLE peripheral advertising, distance characteristic notifications, and Flutter BLE client integration.
- [ ] **Phase 4: Mobile UI & Alerts** — Real-time distance gauge, safety zones, and audio/visual proximity alerts.
- [ ] **Phase 5: Firebase Cloud Integration** — Session history persistence and user preferences.
- [ ] **Phase 6: Testing & Polishing** — End-to-end hardware validation, CI workflows, and documentation updates.

---

## Setup Instructions

### Firmware (`firmware/`)

1. Install [PlatformIO Core](https://docs.platformio.org/en/latest/core/installation/index.html) or the PlatformIO IDE extension.
2. Navigate to the firmware directory and build the project:
   ```bash
   cd firmware
   pio run
   ```
3. To open the serial monitor (115200 baud) after flashing:
   ```bash
   pio device monitor -b 115200
   ```

### Mobile Application (`mobile/parksense_app/`)

1. Ensure [Flutter](https://docs.flutter.dev/get-started/install) and Android tooling are installed (`flutter doctor`).
2. Navigate to the Flutter project directory and fetch dependencies:
   ```bash
   cd mobile/parksense_app
   flutter pub get
   ```
3. Run static analysis and tests:
   ```bash
   flutter analyze
   flutter test
   ```
4. Launch on a connected Android device or emulator:
   ```bash
   flutter run
   ```

---

## Current Development Status

**Phase 1 — Repository & Architecture Initialization Complete.**

- Clean repository structure created with placeholder documentation.
- Minimal ESP32 PlatformIO project configured (`esp32dev`, Arduino framework, `115200` baud).
- Minimal Material 3 Flutter application (`parksense_app`) initialized for Android.
- Sensor reading, BLE GATT, full mobile UI, and Firebase integration are intentionally deferred to subsequent phases.

---

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
