// lib/features/events/models/event_model.dart
//
// PURPOSE: Feature-local data model for an Event.
// Includes Hive serialization fields, entity↔model conversion,
// and a toJson() method used by the sync queue serializer.

import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class EventModel extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String name;
  @HiveField(2) String description;
  @HiveField(3) String venue;
  @HiveField(4) String organizerName;
  @HiveField(5) DateTime startTime;
  @HiveField(6) DateTime endTime;
  @HiveField(7) int maxCapacity;
  @HiveField(8) int checkedInCount;
  @HiveField(9) String status;          // 'upcoming'|'active'|'completed'|'cancelled'
  @HiveField(10) bool isOfflineCreated;
  @HiveField(11) DateTime createdAt;
  @HiveField(12) String? firebaseId;

  EventModel({
    required this.id,
    required this.name,
    required this.description,
    required this.venue,
    required this.organizerName,
    required this.startTime,
    required this.endTime,
    required this.maxCapacity,
    required this.checkedInCount,
    required this.status,
    required this.isOfflineCreated,
    required this.createdAt,
    this.firebaseId,
  });

  // ── Computed helpers ──────────────────────────────────────────
  double get occupancyRate => maxCapacity > 0 ? checkedInCount / maxCapacity : 0;
  int    get remaining     => maxCapacity - checkedInCount;
  bool   get isFull        => checkedInCount >= maxCapacity;
  bool   get isActive      => status == 'active';

  // ── JSON for sync queue ───────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'description': description, 'venue': venue,
    'organizerName': organizerName, 'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(), 'maxCapacity': maxCapacity,
    'checkedInCount': checkedInCount, 'status': status,
    'isOfflineCreated': isOfflineCreated, 'createdAt': createdAt.toIso8601String(),
    'firebaseId': firebaseId,
  };

  factory EventModel.fromJson(Map<String, dynamic> j) => EventModel(
    id: j['id'], name: j['name'], description: j['description'],
    venue: j['venue'], organizerName: j['organizerName'],
    startTime: DateTime.parse(j['startTime']),
    endTime:   DateTime.parse(j['endTime']),
    maxCapacity: j['maxCapacity'], checkedInCount: j['checkedInCount'],
    status: j['status'], isOfflineCreated: j['isOfflineCreated'],
    createdAt: DateTime.parse(j['createdAt']), firebaseId: j['firebaseId'],
  );
}
