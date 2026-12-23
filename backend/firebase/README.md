# Firebase Backend Integration (Planned)

This directory is reserved for Firebase configuration, security rules, and backend integration documentation for **ParkSense**.

## Intended Scope

Firebase will be used strictly for **cloud-backed features** where persistence, synchronization, or user account management is required—never for real-time obstacle distance streaming (which is handled locally over Bluetooth Low Energy).

Planned cloud-backed capabilities include:
- **Authentication:** Optional user sign-in for syncing preferences and parking history across devices.
- **Cloud Firestore:** Storing completed parking session summaries, safety events, and user-configurable alert thresholds.
- **Security Rules:** Per-user access control for stored session data.

## Current Status

- **Not yet configured.** No Firebase project has been created or linked in Phase 1.
- No credentials, `google-services.json`, `GoogleService-Info.plist`, or service account keys are committed to this repository.
- Firebase setup and dependency integration will be performed in a dedicated later phase after architecture decisions are finalized.
