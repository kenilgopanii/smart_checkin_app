// lib/shared/constants/app_constants.dart
//
// PURPOSE: App-wide constant values. No magic strings or numbers anywhere
// else in the codebase — always reference these named constants.

class AppConstants {
  AppConstants._();

  // ── App Info ──────────────────────────────────────────────────────────────
  static const String appName    = 'Smart Check-in';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Manage Events. Track Attendance.';

  // ── Hive Box Names ────────────────────────────────────────────────────────
  static const String eventsBox      = 'events_box';
  static const String participantsBox = 'participants_box';
  static const String checkinsBox    = 'checkins_box';
  static const String settingsBox    = 'settings_box';
  static const String syncQueueBox   = 'sync_queue_box';

  // ── SharedPreferences Keys ───────────────────────────────────────────────
  static const String keyUserName    = 'user_name';
  static const String keyUserEmail   = 'user_email';
  static const String keyOrgName     = 'org_name';
  static const String keyIsLoggedIn  = 'is_logged_in';
  static const String keyAutoSync    = 'auto_sync';
  static const String keyLastSync    = 'last_sync';

  // ── Business Rules ────────────────────────────────────────────────────────
  static const int    qrScanCooldownMs    = 1500;   // prevent double-scans
  static const double capacityWarning     = 0.75;   // 75% → yellow
  static const double capacityCritical    = 0.90;   // 90% → red

  // ── Date Formats ─────────────────────────────────────────────────────────
  static const String dateFormat     = 'dd MMM yyyy';
  static const String timeFormat     = 'hh:mm a';
  static const String dateTimeFormat = 'dd MMM yyyy • hh:mm a';

  // ── Hive Type IDs ─────────────────────────────────────────────────────────
  static const int eventTypeId      = 0;
  static const int participantTypeId = 1;
  static const int checkinLogTypeId = 2;
  static const int syncItemTypeId   = 3;
}
