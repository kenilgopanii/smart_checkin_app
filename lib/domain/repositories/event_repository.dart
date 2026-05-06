// lib/domain/repositories/event_repository.dart
import '../entities/event_entity.dart';

abstract class EventRepository {
  Future<List<EventEntity>> getAllEvents();
  Future<EventEntity?> getEventById(String id);
  Future<EventEntity> createEvent(EventEntity event);
  Future<EventEntity> updateEvent(EventEntity event);
  Future<void> deleteEvent(String id);
  Future<void> incrementCheckinCount(String eventId);
  Future<List<EventEntity>> getActiveEvents();
  Stream<EventEntity> watchEvent(String id);
}
