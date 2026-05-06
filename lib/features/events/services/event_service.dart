// lib/features/events/services/event_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/event_model.dart';
import '../../../shared/constants/app_constants.dart';

class EventService {
  final _uuid = const Uuid();

  Box get _box => Hive.box(AppConstants.eventsBox);

  // --- READ --------------------------------------------------------
  List<EventModel> getAll() {
    final maps = _box.values.cast<Map>();
    final events = maps.map((m) => EventModel.fromMap(Map<String, dynamic>.from(m))).toList();
    events.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return events;
  }

  EventModel? getById(String id) {
    try { 
      final maps = _box.values.cast<Map>();
      final match = maps.firstWhere((e) => e['id'] == id);
      return EventModel.fromMap(Map<String, dynamic>.from(match));
    } catch (_) { return null; }
  }

  List<EventModel> getActive() {
    final maps = _box.values.cast<Map>();
    return maps.where((e) => e['status'] == 'active').map((m) => EventModel.fromMap(Map<String, dynamic>.from(m))).toList();
  }

  Stream<BoxEvent> watchBox() => _box.watch();

  // --- CREATE ------------------------------------------------------
  Future<EventModel> create({
    required String name, required String description,
    required String venue, required String organizerName,
    required DateTime startTime, required DateTime endTime,
    required int maxCapacity,
  }) async {
    final model = EventModel(
      id: _uuid.v4(), name: name, description: description,
      venue: venue, organizerName: organizerName,
      startTime: startTime, endTime: endTime,
      maxCapacity: maxCapacity, checkedInCount: 0,
      status: 'upcoming', isOfflineCreated: true,
      createdAt: DateTime.now(),
    );
    await _box.put(model.id, model.toMap());
    return model;
  }

  // --- UPDATE ------------------------------------------------------
  Future<void> update(EventModel model) => _box.put(model.id, model.toMap());

  // --- STATUS TRANSITIONS ------------------------------------------
  Future<void> activate(String id) async {
    final m = getById(id);
    if (m == null) return;
    m.status = 'active';
    await update(m);
  }

  Future<void> complete(String id) async {
    final m = getById(id);
    if (m == null) return;
    m.status = 'completed';
    await update(m);
  }

  // --- INCREMENT CHECK-IN COUNT ------------------------------------
  Future<void> incrementCount(String eventId) async {
    final m = getById(eventId);
    if (m == null) return;
    m.checkedInCount += 1;
    await update(m);
  }

  // --- DELETE ------------------------------------------------------
  Future<void> delete(String id) => _box.delete(id);
}
