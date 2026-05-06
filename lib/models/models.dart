// lib/models/models.dart
//
// Barrel export — import this single file to access all models and adapters.
// Usage: import 'package:smart_checkin_app/models/models.dart';

export 'event_model.dart';
export 'participant_model.dart';
export 'checkin_log_model.dart';
export 'sync_queue_model.dart';

// Adapters are exported via the 'part' directive in each model file.
// Register them all in main.dart:
//
//   Hive.registerAdapter(EventModelAdapter());
//   Hive.registerAdapter(ParticipantModelAdapter());
//   Hive.registerAdapter(CheckInLogModelAdapter());
//   Hive.registerAdapter(SyncQueueModelAdapter());
