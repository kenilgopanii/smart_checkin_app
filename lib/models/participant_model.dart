// lib/models/participant_model.dart
//
// Model: Participant
// Hive TypeID: 1
// Represents a registered participant for an event.
// qrCode is the unique payload embedded in their QR ticket.
// isCheckedIn + checkInTime are mutated during the check-in flow.

import 'package:hive/hive.dart';

part 'adapters/participant_adapter.dart';

// ─────────────────────────────────────────────────────────────
// Model: ParticipantModel
// ─────────────────────────────────────────────────────────────
@HiveType(typeId: 1)
class ParticipantModel extends HiveObject {
  // ── Fields ─────────────────────────────────────────────────
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String qrCode; // unique QR payload: 'CHECKIN:{eventId}:{uuid}'

  @HiveField(3)
  bool isCheckedIn;

  @HiveField(4)
  DateTime? checkInTime; // null until checked in

  @HiveField(5)
  String eventId; // FK → events_box

  @HiveField(6)
  String? email;

  @HiveField(7)
  String? phone;

  @HiveField(8)
  String studentId; // unique per event: student roll / employee ID

  @HiveField(9)
  String? department;

  @HiveField(10)
  String? checkInMethod; // 'qr' | 'manual' | null (not yet checked in)

  @HiveField(11)
  DateTime registeredAt;

  @HiveField(12)
  bool isSynced;

  // ── Constructor ────────────────────────────────────────────
  ParticipantModel({
    required this.id,
    required this.name,
    required this.qrCode,
    this.isCheckedIn = false,
    this.checkInTime,
    required this.eventId,
    this.email,
    this.phone,
    required this.studentId,
    this.department,
    this.checkInMethod,
    required this.registeredAt,
    this.isSynced = false,
  });

  // ── Computed properties ────────────────────────────────────
  /// Returns display-friendly check-in status
  String get statusLabel => isCheckedIn ? 'Checked In' : 'Not Checked In';

  /// True if participant belongs to the given event
  bool belongsTo(String eId) => eventId == eId;

  // ── copyWith ───────────────────────────────────────────────
  ParticipantModel copyWith({
    String? id,
    String? name,
    String? qrCode,
    bool? isCheckedIn,
    DateTime? checkInTime,
    String? eventId,
    String? email,
    String? phone,
    String? studentId,
    String? department,
    String? checkInMethod,
    DateTime? registeredAt,
    bool? isSynced,
  }) {
    return ParticipantModel(
      id:            id            ?? this.id,
      name:          name          ?? this.name,
      qrCode:        qrCode        ?? this.qrCode,
      isCheckedIn:   isCheckedIn   ?? this.isCheckedIn,
      checkInTime:   checkInTime   ?? this.checkInTime,
      eventId:       eventId       ?? this.eventId,
      email:         email         ?? this.email,
      phone:         phone         ?? this.phone,
      studentId:     studentId     ?? this.studentId,
      department:    department    ?? this.department,
      checkInMethod: checkInMethod ?? this.checkInMethod,
      registeredAt:  registeredAt  ?? this.registeredAt,
      isSynced:      isSynced      ?? this.isSynced,
    );
  }

  // ── toMap ──────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
    'id':            id,
    'name':          name,
    'qrCode':        qrCode,
    'isCheckedIn':   isCheckedIn,
    'checkInTime':   checkInTime?.toIso8601String(),
    'eventId':       eventId,
    'email':         email,
    'phone':         phone,
    'studentId':     studentId,
    'department':    department,
    'checkInMethod': checkInMethod,
    'registeredAt':  registeredAt.toIso8601String(),
    'isSynced':      isSynced,
  };

  // ── fromMap ────────────────────────────────────────────────
  factory ParticipantModel.fromMap(Map<String, dynamic> map) =>
      ParticipantModel(
        id:            map['id']         as String,
        name:          map['name']       as String,
        qrCode:        map['qrCode']     as String,
        isCheckedIn:   map['isCheckedIn'] as bool? ?? false,
        checkInTime:   map['checkInTime'] != null
                           ? DateTime.parse(map['checkInTime'] as String)
                           : null,
        eventId:       map['eventId']     as String,
        email:         map['email']       as String?,
        phone:         map['phone']       as String?,
        studentId:     map['studentId']   as String,
        department:    map['department']  as String?,
        checkInMethod: map['checkInMethod'] as String?,
        registeredAt:  DateTime.parse(map['registeredAt'] as String),
        isSynced:      map['isSynced']    as bool? ?? false,
      );

  // ── JSON helpers ───────────────────────────────────────────
  factory ParticipantModel.fromJson(Map<String, dynamic> json) =>
      ParticipantModel.fromMap(json);

  Map<String, dynamic> toJson() => toMap();

  // ── toString ───────────────────────────────────────────────
  @override
  String toString() =>
      'ParticipantModel(id: $id, name: $name, studentId: $studentId, '
      'isCheckedIn: $isCheckedIn)';

  // ── Equality ───────────────────────────────────────────────
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParticipantModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
