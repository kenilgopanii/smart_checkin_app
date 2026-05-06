// lib/models/checkin_log_model.dart
//
// Model: CheckInLog
// Hive TypeID: 2
// Immutable audit trail entry created on EVERY check-in attempt —
// both successful and duplicate/failed ones.
//
// Why log duplicates?
//   Security & analytics: know how many people tried to re-enter,
//   which gate had issues, and provide a full timestamp audit.

import 'package:hive/hive.dart';

part 'adapters/checkin_log_adapter.dart';

// ─────────────────────────────────────────────────────────────
// Enum: CheckInStatus
// ─────────────────────────────────────────────────────────────
enum CheckInStatus {
  success,    // First-time valid check-in
  duplicate,  // Already checked in earlier
  notFound,   // QR/ID not in participant list
  capacityFull, // Event at max capacity
  eventInactive // Event not in 'active' state
}

extension CheckInStatusX on CheckInStatus {
  String get label => switch (this) {
    CheckInStatus.success       => 'Success',
    CheckInStatus.duplicate     => 'Duplicate',
    CheckInStatus.notFound      => 'Not Found',
    CheckInStatus.capacityFull  => 'Capacity Full',
    CheckInStatus.eventInactive => 'Event Inactive',
  };

  bool get isSuccess => this == CheckInStatus.success;

  static CheckInStatus fromString(String s) =>
      CheckInStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => CheckInStatus.notFound,
      );
}

// ─────────────────────────────────────────────────────────────
// Model: CheckInLogModel
// ─────────────────────────────────────────────────────────────
@HiveType(typeId: 2)
class CheckInLogModel extends HiveObject {
  // ── Fields ─────────────────────────────────────────────────
  @HiveField(0)
  String id; // UUID v4 — unique log entry ID

  @HiveField(1)
  String participantId; // FK → participants_box

  @HiveField(2)
  String eventId; // FK → events_box

  @HiveField(3)
  DateTime timestamp; // Exact moment the check-in was attempted

  @HiveField(4)
  String status; // CheckInStatus.name (string for Hive compatibility)

  @HiveField(5)
  String? participantName; // Denormalised — avoids extra Hive lookup in UI

  @HiveField(6)
  String? studentId; // Denormalised — for fast search in LogsScreen

  @HiveField(7)
  String method; // 'qr' | 'manual'

  @HiveField(8)
  bool isSynced; // false = pending Firebase upload

  @HiveField(9)
  String? notes; // Optional: gate number, operator note, etc.

  // ── Constructor ────────────────────────────────────────────
  CheckInLogModel({
    required this.id,
    required this.participantId,
    required this.eventId,
    required this.timestamp,
    required this.status,
    this.participantName,
    this.studentId,
    required this.method,
    this.isSynced = false,
    this.notes,
  });

  // ── Computed properties ────────────────────────────────────
  CheckInStatus get checkInStatus => CheckInStatusX.fromString(status);

  bool get isSuccessful => checkInStatus.isSuccess;

  bool get isDuplicate => checkInStatus == CheckInStatus.duplicate;

  // ── copyWith ───────────────────────────────────────────────
  CheckInLogModel copyWith({
    String? id,
    String? participantId,
    String? eventId,
    DateTime? timestamp,
    String? status,
    String? participantName,
    String? studentId,
    String? method,
    bool? isSynced,
    String? notes,
  }) {
    return CheckInLogModel(
      id:              id              ?? this.id,
      participantId:   participantId   ?? this.participantId,
      eventId:         eventId         ?? this.eventId,
      timestamp:       timestamp       ?? this.timestamp,
      status:          status          ?? this.status,
      participantName: participantName ?? this.participantName,
      studentId:       studentId       ?? this.studentId,
      method:          method          ?? this.method,
      isSynced:        isSynced        ?? this.isSynced,
      notes:           notes           ?? this.notes,
    );
  }

  // ── toMap ──────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
    'id':              id,
    'participantId':   participantId,
    'eventId':         eventId,
    'timestamp':       timestamp.toIso8601String(),
    'status':          status,
    'participantName': participantName,
    'studentId':       studentId,
    'method':          method,
    'isSynced':        isSynced,
    'notes':           notes,
  };

  // ── fromMap ────────────────────────────────────────────────
  factory CheckInLogModel.fromMap(Map<String, dynamic> map) =>
      CheckInLogModel(
        id:              map['id']              as String,
        participantId:   map['participantId']   as String,
        eventId:         map['eventId']         as String,
        timestamp:       DateTime.parse(map['timestamp'] as String),
        status:          map['status']          as String,
        participantName: map['participantName'] as String?,
        studentId:       map['studentId']       as String?,
        method:          map['method']          as String? ?? 'manual',
        isSynced:        map['isSynced']        as bool? ?? false,
        notes:           map['notes']           as String?,
      );

  // ── JSON helpers ───────────────────────────────────────────
  factory CheckInLogModel.fromJson(Map<String, dynamic> json) =>
      CheckInLogModel.fromMap(json);

  Map<String, dynamic> toJson() => toMap();

  // ── toString ───────────────────────────────────────────────
  @override
  String toString() =>
      'CheckInLogModel(id: $id, participant: $participantName, '
      'status: $status, method: $method, timestamp: $timestamp)';

  // ── Equality ───────────────────────────────────────────────
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckInLogModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
