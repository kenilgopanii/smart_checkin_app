# Smart Event Check-in & Crowd Management App

A Flutter mobile application for managing event participant check-ins using QR codes or manual entry. Tracks attendance in real time, prevents duplicate entries, supports offline-first functionality, and synchronizes data when internet is restored.

## Features

- 📅 **Event Management** — Create, activate, complete events with capacity limits
- 📷 **QR Code Check-in** — Live camera scan with 1.5s cooldown guard
- ⌨️ **Manual Validation** — Enter student/employee ID with real-time search
- 📊 **Live Dashboard** — Crowd gauge, hourly chart, recent activity feed
- 🔌 **Offline-First** — Full functionality with no internet (Hive local DB)
- 🔄 **Auto Sync** — Syncs to Firebase when connectivity is restored
- 🚫 **Duplicate Prevention** — Hard block on already-checked-in participants
- 🏟️ **Capacity Enforcement** — Warns at 75%, blocks at 100% capacity

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x |
| State Management | Riverpod |
| Local Database | Hive (offline-first) |
| Navigation | GoRouter |
| QR Scanning | mobile_scanner |
| Charts | fl_chart |
| Animation | flutter_animate |
| Cloud Sync (optional) | Firebase Firestore |

## Architecture

Feature-first + Clean Architecture hybrid:

```
lib/
├── app/          # Routes, theme, DI
├── shared/       # Constants, utils, extensions, shared widgets
├── database/     # Hive service, adapters, schema docs
├── modules/      # offline_sync + qr_scanner cross-cutting modules
├── features/     # auth, events, checkin, dashboard, participants, logs, settings
└── domain/       # Entities, use cases, repository interfaces (clean arch)
```

## Getting Started

### Prerequisites
- Flutter 3.x (`flutter --version`)
- Android SDK or Xcode

### Setup

```bash
# Install dependencies
flutter pub get

# Add Poppins fonts to assets/fonts/ (from fonts.google.com)
# Then run
flutter run
```

### Android Camera Permission
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-feature android:name="android.hardware.camera" android:required="false"/>
```

### Firebase (Optional Sync)
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

## Project Structure

See [Architecture Document](docs/architecture.md) for full folder tree and explanation.

## Screens

| Screen | Route | Description |
|---|---|---|
| Splash | `/` | Animated logo, auto-navigation |
| Login | `/login` | User profile setup (offline) |
| Events | `/events` | Event list with capacity bars |
| Event Setup | `/events/setup` | Create / edit event |
| Check-in | `/checkin?eventId=` | QR scanner + manual entry |
| Dashboard | `/dashboard?eventId=` | Live crowd monitoring |
| Logs | `/logs?eventId=` | Attendance audit trail |
| Settings | `/settings` | Sync control, profile |

---
Built for university event management • Offline-first • Flutter 3.x
