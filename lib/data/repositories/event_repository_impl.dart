// lib/data/repositories/event_repository_impl.dart
import '../../domain/entities/event_entity.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/local/hive_event_datasource.dart';
import '../models/event_model.dart';

class EventRepositoryImpl implements EventRepository {
  final HiveEventDataSource _local;

  EventRepositoryImpl({required HiveEventDataSource local}) : _local = local;

  @override
  Future<List<EventEntity>> getAllEvents() async {
    return _local.getAllEvents().map((m) => m.toEntity()).toList();
  }

  @override
  Future<EventEntity?> getEventById(String id) async {
    return _local.getEventById(id)?.toEntity();
  }

  @override
  Future<EventEntity> createEvent(EventEntity event) async {
    final model = EventModel.fromEntity(event);
    await _local.saveEvent(model);
    return model.toEntity();
  }

  @override
  Future<EventEntity> updateEvent(EventEntity event) async {
    final model = EventModel.fromEntity(event);
    await _local.saveEvent(model);
    return model.toEntity();
  }

  @override
  Future<void> deleteEvent(String id) async {
    await _local.deleteEvent(id);
  }

  @override
  Future<void> incrementCheckinCount(String eventId) async {
    await _local.incrementCheckinCount(eventId);
  }

  @override
  Future<List<EventEntity>> getActiveEvents() async {
    return _local.getActiveEvents().map((m) => m.toEntity()).toList();
  }

  @override
  Stream<EventEntity> watchEvent(String id) {
    return _local.watchEvent(id).where((m) => m != null).map((m) => m!.toEntity());
  }
}
