// lib/domain/entities/event_entity.dart

enum EventStatus { upcoming, active, completed, cancelled }

class EventEntity {
  final String id;
  final String name;
  final String description;
  final String venue;
  final String organizerName;
  final DateTime startTime;
  final DateTime endTime;
  final int maxCapacity;
  final int checkedInCount;
  final EventStatus status;
  final bool isOfflineCreated;
  final DateTime createdAt;
  final String? firebaseId;

  const EventEntity({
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

  double get occupancyRate =>
      maxCapacity > 0 ? checkedInCount / maxCapacity : 0.0;

  int get remainingCapacity => maxCapacity - checkedInCount;

  bool get isFull => checkedInCount >= maxCapacity;

  bool get isActive => status == EventStatus.active;

  EventEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? venue,
    String? organizerName,
    DateTime? startTime,
    DateTime? endTime,
    int? maxCapacity,
    int? checkedInCount,
    EventStatus? status,
    bool? isOfflineCreated,
    DateTime? createdAt,
    String? firebaseId,
  }) {
    return EventEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      venue: venue ?? this.venue,
      organizerName: organizerName ?? this.organizerName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      checkedInCount: checkedInCount ?? this.checkedInCount,
      status: status ?? this.status,
      isOfflineCreated: isOfflineCreated ?? this.isOfflineCreated,
      createdAt: createdAt ?? this.createdAt,
      firebaseId: firebaseId ?? this.firebaseId,
    );
  }
}
