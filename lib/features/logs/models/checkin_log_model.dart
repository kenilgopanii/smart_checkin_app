// lib/features/logs/models/checkin_log_model.dart
//
// PURPOSE: Immutable log entry created on every check-in attempt
// (success AND duplicate). Used for the audit trail in LogsScreen
// and the real-time activity feed in DashboardScreen.
// isDuplicate=true means the participant was already checked in.
// isSynced=false means this log is in the offline sync queue.

import 'package:hive/hive.dart';

@HiveType(typeId: 2)
class CheckinLogModel extends HiveObject {
  @HiveField(0) String   id;
  @HiveField(1) String   eventId;
  @HiveField(2) String   participantId;
  @HiveField(3) String   participantName;   // denormalised
  @HiveField(4) String   studentId;         // denormalised for search
  @HiveField(5) String   method;            // 'qr' | 'manual'
  @HiveField(6) DateTime timestamp;
  @HiveField(7) bool     isDuplicate;
  @HiveField(8) bool     isSynced;

  CheckinLogModel({
    required this.id, required this.eventId, required this.participantId,
    required this.participantName, required this.studentId, required this.method,
    required this.timestamp, required this.isDuplicate, required this.isSynced,
  });
}
