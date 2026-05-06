// lib/features/events/services/event_service.dart
//
// PURPOSE: Business logic for event CRUD and status transitions.
// The service is the single source of mutation — it reads from and
// writes to Hive and enqueues sync operations when offline.
// Providers call this service; screens never touch Hive directly.

import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/event_model.dart';
import '../../../shared/constants/app_constants.dart';

class EventService {
  final _uuid = const Uuid();

  Box<EventModel> get _box => Hive.box<EventModel>(AppConstants.eventsBox);

  // ── READ ──────────────────────────────────────────────────────
  List<EventModel> getAll() => _box.values.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  EventModel? getById(String id) {
    try { return _box.values.firstWhere((e) => e.id == id); }
    catch (_) { return null; }
  }

  List<EventModel> getActive() =>
      _box.values.where((e) => e.status == 'active').toList();

  Stream<BoxEvent> watchBox() => _box.watch();

  // ── CREATE ────────────────────────────────────────────────────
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
    await _box.put(model.id, model);
    return model;
  }

  // ── UPDATE ────────────────────────────────────────────────────
  Future<void> update(EventModel model) => _box.put(model.id, model);

  // ── STATUS TRANSITIONS ────────────────────────────────────────
  Future<void> activate(String id) async {
    final m = getById(id);
    if (m == null) return;
    m.status = 'active';
    await m.save();
  }

  Future<void> complete(String id) async {
    final m = getById(id);
    if (m == null) return;
    m.status = 'completed';
    await m.save();
  }

  // ── INCREMENT CHECK-IN COUNT ──────────────────────────────────
  Future<void> incrementCount(String eventId) async {
    final m = getById(eventId);
    if (m == null) return;
    m.checkedInCount += 1;
    await m.save();
  }

  // ── DELETE ────────────────────────────────────────────────────
  Future<void> delete(String id) => _box.delete(id);
}
