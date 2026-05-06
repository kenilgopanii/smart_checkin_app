// lib/domain/usecases/event/manage_event_usecase.dart
import '../../entities/event_entity.dart';
import '../../repositories/event_repository.dart';
import 'package:uuid/uuid.dart';

class ManageEventUseCase {
  final EventRepository _eventRepo;
  final Uuid _uuid = const Uuid();

  ManageEventUseCase({required EventRepository eventRepo})
      : _eventRepo = eventRepo;

  Future<List<EventEntity>> getAllEvents() => _eventRepo.getAllEvents();

  Future<EventEntity?> getEvent(String id) => _eventRepo.getEventById(id);

  Future<EventEntity> createEvent({
    required String name,
    required String description,
    required String venue,
    required String organizerName,
    required DateTime startTime,
    required DateTime endTime,
    required int maxCapacity,
  }) async {
    final event = EventEntity(
      id: _uuid.v4(),
      name: name,
      description: description,
      venue: venue,
      organizerName: organizerName,
      startTime: startTime,
      endTime: endTime,
      maxCapacity: maxCapacity,
      checkedInCount: 0,
      status: EventStatus.upcoming,
      isOfflineCreated: true,
      createdAt: DateTime.now(),
    );
    return _eventRepo.createEvent(event);
  }

  Future<EventEntity> activateEvent(String id) async {
    final event = await _eventRepo.getEventById(id);
    if (event == null) throw Exception('Event not found');
    return _eventRepo.updateEvent(event.copyWith(status: EventStatus.active));
  }

  Future<EventEntity> completeEvent(String id) async {
    final event = await _eventRepo.getEventById(id);
    if (event == null) throw Exception('Event not found');
    return _eventRepo.updateEvent(event.copyWith(status: EventStatus.completed));
  }

  Future<void> deleteEvent(String id) => _eventRepo.deleteEvent(id);

  Future<List<EventEntity>> getActiveEvents() => _eventRepo.getActiveEvents();
}
