# Smart Event Check-in & Crowd Management App

![Flutter Version](https://img.shields.io/badge/Flutter-3.11.0+-blue.svg)
![Riverpod](https://img.shields.io/badge/State_Management-Riverpod-007acc.svg)
![Database](https://img.shields.io/badge/Database-Hive%20%7C%20Firebase-FFCA28.svg)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-brightgreen.svg)

A high-performance, offline-first Flutter mobile application designed for universities and organizations to securely and efficiently manage event check-ins. Built with a robust Clean/Feature-First architecture, Riverpod state management, and real-time offline-to-cloud synchronization.

---

## 📌 Project Overview

Managing hundreds of attendees using paper lists or unstable internet connections is error-prone. The **Smart Event Check-in App** solves this by providing a lightning-fast QR scanner and manual entry system that operates **100% offline**, automatically queuing and syncing data to Firebase as soon as connectivity is restored.

It prevents duplicate entries, enforces venue capacity limits via real-time dashboard analytics, and logs every interaction cleanly.

## ✨ Features

- **Offline-First Synchronization**: Built on top of Hive. Check in attendees with zero internet latency; data auto-syncs securely to Firestore when online.
- **Lightning QR Scanner**: Custom-painted MobileScanner viewfinder with built-in 1.5-second anti-spam cooldowns.
- **Duplicate Prevention**: Cross-references local Hive boxes and cloud records to immediately block and flag duplicate entry attempts.
- **Live Crowd Dashboard**: Real-time `fl_chart` analytics displaying occupancy donuts, 24-hour peak flow charts, and real-time crowd level warnings (Safe/Moderate/Full).
- **Comprehensive Logs & Search**: A fully searchable, filterable (QR vs Manual, Success vs Duplicate) live audit trail of every entry.
- **Modern Glassmorphism UI**: High-end Material 3 implementation with staggered animations (`flutter_animate`) and a cohesive 'Deep Indigo' dark mode.

---

## 📸 Screenshots

| Dashboard | QR Scanner | Setup Event | Check-in Logs |
| :---: | :---: | :---: | :---: |
| *(Add dashboard.png here)* | *(Add scanner.png here)* | *(Add setup.png here)* | *(Add logs.png here)* |

---

## 🛠 Tech Stack

| Category | Technology / Package |
| --- | --- |
| **Framework** | Flutter (Dart) |
| **State Management** | `flutter_riverpod` (v2.x) |
| **Local Database** | `hive_flutter` (NoSQL, lightning fast reads) |
| **Cloud Backend** | Firebase Auth + Cloud Firestore |
| **Routing** | `go_router` (Stateful Shell Routes) |
| **UI & Animations** | `flutter_animate`, `fl_chart`, Material 3 |
| **QR Scanning** | `mobile_scanner` |

---

## 📁 Architecture & Folder Structure

This app utilizes a hybrid **Feature-First / Clean Architecture**.

```text
lib/
 ├── app/                      # Bootstrapping (Router, Global Providers, Main Scaffold)
 ├── core/                     # Cross-cutting constants, App Theme, error definitions
 ├── modules/                  # Standalone shared engines
 │    ├── offline_sync/        # Background queue engine and connectivity listeners
 │    └── firebase/            # Firestore and Auth wrappers
 ├── features/                 # Self-contained feature modules
 │    ├── checkin/             # QR Scanner, manual entry, and validation rules
 │    ├── dashboard/           # Real-time charts and crowd algorithms
 │    ├── events/              # Event CRUD and landing page
 │    ├── logs/                # Searchable audit trail
 │    ├── participants/        # Attendee directory
 │    └── settings/            # Sync queue management controls
 └── main.dart                 # Multi-staged bootup sequence
```

---

## 🌐 The Offline-First Sync Engine

The core philosophy of this app is **Speed & Reliability**.
1. **Local Writes**: When an attendee scans their QR code, the application validates and writes the result *only* to local Hive storage, instantly updating the UI.
2. **Queueing**: A background task enqueues this operation into a specialized `sync_queue_box` as a JSON payload.
3. **Background Syncing**: The `SyncNotifier` utilizes `connectivity_plus` to monitor network states. When an internet connection is established, it flushes the queue to Firebase Firestore in batches.
4. **Retry Logic**: If a Firebase operation fails, the system increments a retry counter (up to 5 attempts) before permanently marking the item as "failed," which the user can manually restart via the Settings page.

---

## ⚙️ Installation & Setup

### Prerequisites
- Flutter SDK `^3.11.0`
- Android Studio / Xcode

### 1. Clone the repository
```bash
git clone https://github.com/yourusername/smart-event-checkin.git
cd smart-event-checkin
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Firebase Setup
This app requires a Firebase project to operate the Cloud Sync functionality.
1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Firestore Database** and **Email/Password Authentication**.
3. Use the `flutterfire_cli` to configure your local project:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   *(This will automatically generate the required `firebase_options.dart` file).*

### 4. Run the Application
```bash
flutter run
```

---

## 🚀 Future Improvements

- [ ] **Data Export**: Allow administrators to export `CheckinLogs` to CSV or PDF directly from the device.
- [ ] **Push Notifications**: FCM integration to alert staff when the venue reaches 95% capacity.
- [ ] **Multi-device Live Sync**: WebSockets or direct Firestore Streams to sync checked-in counts across multiple scanner devices at different doors simultaneously.
- [ ] **ID Badge Printing**: Connect to portable Bluetooth printers to print attendee badges upon successful check-in.

---
*Developed with Flutter, Riverpod, and ❤️*
