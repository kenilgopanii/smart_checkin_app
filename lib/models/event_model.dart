// lib/models/event_model.dart
//
// Model: Event
// Hive TypeID: 0
// Represents a single event that participants check in to.
// Tracks real-time occupancy via checkedInCount / maxCapacity.

import 'package:hive/hive.dart';

part 'adapters/event_adapter.dart';

// ─────────────────────────────────────────────────────────────
// Enum: EventStatus
// ─────────────────────────────────────────────────────────────
enum EventStatus { upcoming, active, completed, cancelled }

extension EventStatusX on EventStatus {
  String get label => name[0].toUpperCase() + name.substring(1);

  bool get isActive => this == EventStatus.active;

  static EventStatus fromString(String s) =>
      EventStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => EventStatus.upcoming,
      );
}

// ─────────────────────────────────────────────────────────────
// Model: EventModel
// ─────────────────────────────────────────────────────────────
@HiveType(typeId: 0)
class EventModel extends HiveObject {
  // ── Fields ─────────────────────────────────────────────────
  @HiveField(0)
  String id;

  @HiveField(1)
  String eventName;

  @HiveField(2)
  DateTime eventDate;

  @HiveField(3)
  int maxCapacity;

  @HiveField(4)
  int checkedInCount;

  @HiveField(5)
  String status; // stored as string; use EventStatusX.fromString()

  @HiveField(6)
  String? venue;

  @HiveField(7)
  String? organizerName;

  @HiveField(8)
  String? description;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  DateTime updatedAt;

  @HiveField(11)
  bool isSynced;

  // ── Constructor ────────────────────────────────────────────
  EventModel({
    required this.id,
    required this.eventName,
    required this.eventDate,
    required this.maxCapacity,
    this.checkedInCount = 0,
    this.status = 'upcoming',
    this.venue,
    this.organizerName,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  // ── Computed properties ────────────────────────────────────
  /// Occupancy as a decimal: 0.0 → 1.0
  double get occupancyRate =>
      maxCapacity > 0 ? checkedInCount / maxCapacity : 0.0;

  /// Remaining available slots
  int get remainingCapacity => maxCapacity - checkedInCount;

  /// Hard cap reached
  bool get isFull => checkedInCount >= maxCapacity;

  /// Status as typed enum
  EventStatus get eventStatus => EventStatusX.fromString(status);

  // ── copyWith ───────────────────────────────────────────────
  EventModel copyWith({
    String? id,
    String? eventName,
    DateTime? eventDate,
    int? maxCapacity,
    int? checkedInCount,
    String? status,
    String? venue,
    String? organizerName,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return EventModel(
      id:             id             ?? this.id,
      eventName:      eventName      ?? this.eventName,
      eventDate:      eventDate      ?? this.eventDate,
      maxCapacity:    maxCapacity    ?? this.maxCapacity,
      checkedInCount: checkedInCount ?? this.checkedInCount,
      status:         status         ?? this.status,
      venue:          venue          ?? this.venue,
      organizerName:  organizerName  ?? this.organizerName,
      description:    description    ?? this.description,
      createdAt:      createdAt      ?? this.createdAt,
      updatedAt:      updatedAt      ?? DateTime.now(),
      isSynced:       isSynced       ?? this.isSynced,
    );
  }

  // ── toMap ──────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
    'id':             id,
    'eventName':      eventName,
    'eventDate':      eventDate.toIso8601String(),
    'maxCapacity':    maxCapacity,
    'checkedInCount': checkedInCount,
    'status':         status,
    'venue':          venue,
    'organizerName':  organizerName,
    'description':    description,
    'createdAt':      createdAt.toIso8601String(),
    'updatedAt':      updatedAt.toIso8601String(),
    'isSynced':       isSynced,
  };

  // ── fromMap ────────────────────────────────────────────────
  factory EventModel.fromMap(Map<String, dynamic> map) => EventModel(
    id:             map['id']             as String,
    eventName:      map['eventName']      as String,
    eventDate:      DateTime.parse(map['eventDate'] as String),
    maxCapacity:    map['maxCapacity']    as int,
    checkedInCount: map['checkedInCount'] as int? ?? 0,
    status:         map['status']         as String? ?? 'upcoming',
    venue:          map['venue']          as String?,
    organizerName:  map['organizerName']  as String?,
    description:    map['description']    as String?,
    createdAt:      DateTime.parse(map['createdAt'] as String),
    updatedAt:      DateTime.parse(map['updatedAt'] as String),
    isSynced:       map['isSynced']       as bool? ?? false,
  );

  // ── JSON helpers ────────────────────────────────────────────
  String toJson() {
    // Use dart:convert in production; keeping pure for exam clarity
    final m = toMap();
    return '{${m.entries.map((e) => '"${e.key}":"${e.value}"').join(',')}}';
  }

  factory EventModel.fromJson(Map<String, dynamic> json) =>
      EventModel.fromMap(json);

  // ── toString ───────────────────────────────────────────────
  @override
  String toString() =>
      'EventModel(id: $id, name: $eventName, status: $status, '
      'capacity: $checkedInCount/$maxCapacity)';

  // ── Equality ───────────────────────────────────────────────
  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is EventModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
