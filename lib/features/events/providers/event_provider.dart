// lib/features/events/providers/event_provider.dart
//
// PURPOSE: Riverpod state layer for the Events feature.
// Exposes the full events list as AsyncValue, individual event lookups,
// and mutation methods (create, activate, complete, delete).
// StateNotifier triggers UI rebuilds automatically on data changes.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/event_model.dart';
import '../services/event_service.dart';

// ── Service provider ──────────────────────────────────────────────
final eventServiceProvider = Provider<EventService>((ref) => EventService());

// ── Events list state ─────────────────────────────────────────────
class EventsNotifier extends StateNotifier<AsyncValue<List<EventModel>>> {
  final EventService _svc;

  EventsNotifier(this._svc) : super(const AsyncLoading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncLoading();
    try {
      state = AsyncData(_svc.getAll());
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  void addMockEvent(EventModel event) {
    if (state is AsyncData) {
      final currentList = state.value!;
      state = AsyncData([event, ...currentList]);
    } else {
      state = AsyncData([event]);
    }
  }

  Future<void> create({
    required String name, required String description,
    required String venue, required String organizerName,
    required DateTime startTime, required DateTime endTime,
    required int maxCapacity,
  }) async {
    await _svc.create(
      name: name, description: description, venue: venue,
      organizerName: organizerName, startTime: startTime,
      endTime: endTime, maxCapacity: maxCapacity,
    );
    await load();
  }

  Future<void> activate(String id)  async { await _svc.activate(id);  await load(); }
  Future<void> complete(String id)  async { await _svc.complete(id);  await load(); }
  Future<void> delete(String id)    async { await _svc.delete(id);    await load(); }
  Future<void> refresh()                  => load();
}

final eventsProvider = StateNotifierProvider<EventsNotifier, AsyncValue<List<EventModel>>>(
  (ref) => EventsNotifier(ref.watch(eventServiceProvider)),
);

// ── Single event by ID ────────────────────────────────────────────
final eventByIdProvider = Provider.family<EventModel?, String>((ref, id) {
  final list = ref.watch(eventsProvider).valueOrNull ?? [];
  try { return list.firstWhere((e) => e.id == id); }
  catch (_) { return null; }
});

// ── Active events only ────────────────────────────────────────────
final activeEventsProvider = Provider<List<EventModel>>((ref) {
  return ref.watch(eventsProvider).valueOrNull
      ?.where((e) => e.status == 'active')
      .toList() ?? [];
});
