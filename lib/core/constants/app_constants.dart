// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Smart Check-in';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Manage Events. Track Attendance.';

  // Hive Box Names
  static const String eventsBox = 'events_box';
  static const String participantsBox = 'participants_box';
  static const String checkinsBox = 'checkins_box';
  static const String settingsBox = 'settings_box';
  static const String syncQueueBox = 'sync_queue_box';

  // Hive Type IDs
  static const int eventModelTypeId = 0;
  static const int participantModelTypeId = 1;
  static const int checkinModelTypeId = 2;
  static const int syncItemModelTypeId = 3;

  // Settings Keys
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyOrgName = 'org_name';
  static const String keyAutoSync = 'auto_sync';
  static const String keyLastSync = 'last_sync';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keySelectedEventId = 'selected_event_id';

  // Limits
  static const int maxParticipantsDefault = 500;
  static const int qrScanCooldownMs = 1500;

  // Date Format
  static const String dateFormat = 'dd MMM yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'dd MMM yyyy • hh:mm a';

  // Animation Durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 400);
  static const Duration animSlow = Duration(milliseconds: 700);

  // Capacity Thresholds (%)
  static const double capacityWarning = 0.75;
  static const double capacityCritical = 0.90;
}
