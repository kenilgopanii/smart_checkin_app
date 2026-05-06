// lib/data/models/event_model.dart
import 'package:hive/hive.dart';
import '../../domain/entities/event_entity.dart';
import '../../core/constants/app_constants.dart';

// Adapter is in event_model.g.dart (manually written - not generated)

@HiveType(typeId: AppConstants.eventModelTypeId)
class EventModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  String venue;

  @HiveField(4)
  String organizerName;

  @HiveField(5)
  DateTime startTime;

  @HiveField(6)
  DateTime endTime;

  @HiveField(7)
  int maxCapacity;

  @HiveField(8)
  int checkedInCount;

  @HiveField(9)
  String status; // stored as string

  @HiveField(10)
  bool isOfflineCreated;

  @HiveField(11)
  DateTime createdAt;

  @HiveField(12)
  String? firebaseId;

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

  factory EventModel.fromEntity(EventEntity e) => EventModel(
        id: e.id,
        name: e.name,
        description: e.description,
        venue: e.venue,
        organizerName: e.organizerName,
        startTime: e.startTime,
        endTime: e.endTime,
        maxCapacity: e.maxCapacity,
        checkedInCount: e.checkedInCount,
        status: e.status.name,
        isOfflineCreated: e.isOfflineCreated,
        createdAt: e.createdAt,
        firebaseId: e.firebaseId,
      );

  EventEntity toEntity() => EventEntity(
        id: id,
        name: name,
        description: description,
        venue: venue,
        organizerName: organizerName,
        startTime: startTime,
        endTime: endTime,
        maxCapacity: maxCapacity,
        checkedInCount: checkedInCount,
        status: EventStatus.values.byName(status),
        isOfflineCreated: isOfflineCreated,
        createdAt: createdAt,
        firebaseId: firebaseId,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'venue': venue,
        'organizerName': organizerName,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'maxCapacity': maxCapacity,
        'checkedInCount': checkedInCount,
        'status': status,
        'isOfflineCreated': isOfflineCreated,
        'createdAt': createdAt.toIso8601String(),
        'firebaseId': firebaseId,
      };

  factory EventModel.fromMap(Map<String, dynamic> m) => EventModel(
        id: m['id'],
        name: m['name'],
        description: m['description'],
        venue: m['venue'],
        organizerName: m['organizerName'],
        startTime: DateTime.parse(m['startTime']),
        endTime: DateTime.parse(m['endTime']),
        maxCapacity: m['maxCapacity'],
        checkedInCount: m['checkedInCount'],
        status: m['status'],
        isOfflineCreated: m['isOfflineCreated'],
        createdAt: DateTime.parse(m['createdAt']),
        firebaseId: m['firebaseId'],
      );
}
