// lib/app/providers/app_providers.dart
//
// ╔══════════════════════════════════════════════════════════════╗
// ║         MASTER RIVERPOD PROVIDER REGISTRY                   ║
// ║                                                              ║
// ║  Single import for every provider in the app.               ║
// ║  Usage:  import 'package:smart_checkin_app/app/providers/   ║
// ║          app_providers.dart';                                ║
// ╚══════════════════════════════════════════════════════════════╝
//
// PROVIDER HIERARCHY
// ──────────────────
//  hiveServiceProvider (Provider)
//      ├─ eventServiceProvider        → eventsProvider (StateNotifier)
//      │       ├─ activeEventsProvider (derived)
//      │       └─ eventByIdProvider   (family)
//      ├─ participantProvider         (StateNotifier family)
//      ├─ checkinProvider             (StateNotifier family)
//      ├─ dashboardProvider           (StateNotifier family)
//      ├─ logsProvider                (StateNotifier family)
//      ├─ allLogsProvider             (StateNotifier)
//      └─ syncProvider                (StateNotifier)
//              ├─ hasPendingSyncProvider (derived)
//              └─ isOnlineProvider       (derived)

library app_providers;

// ── Infrastructure ────────────────────────────────────────────
export '../../database/hive/hive_service.dart';

// ── 1. Event Management ───────────────────────────────────────
export '../../features/events/providers/event_provider.dart';
export '../../features/events/providers/event_setup_provider.dart';

// ── 2. Participant Management ─────────────────────────────────
export '../../features/participants/providers/participant_provider.dart';

// ── 3. Check-in Operations ────────────────────────────────────
export '../../features/checkin/providers/checkin_provider.dart';

// ── 4. Dashboard Statistics ───────────────────────────────────
export '../../features/dashboard/providers/dashboard_provider.dart';

// ── 5. Logs & Search ─────────────────────────────────────────
export '../../features/logs/providers/logs_provider.dart';

// ── 6. Offline Sync ───────────────────────────────────────────
export '../../modules/offline_sync/providers/sync_provider.dart';
export '../../modules/offline_sync/services/sync_service.dart';
