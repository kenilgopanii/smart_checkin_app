// lib/presentation/providers/app_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/hive_event_datasource.dart';
import '../../data/datasources/local/hive_participant_datasource.dart';
import '../../data/datasources/local/hive_checkin_datasource.dart';
import '../../data/repositories/event_repository_impl.dart';
import '../../data/repositories/participant_repository_impl.dart';
import '../../data/repositories/checkin_repository_impl.dart';
import '../../domain/repositories/event_repository.dart';
import '../../domain/repositories/participant_repository.dart';
import '../../domain/repositories/checkin_repository.dart';
import '../../domain/usecases/checkin/process_checkin_usecase.dart';
import '../../domain/usecases/event/manage_event_usecase.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/entities/checkin_log_entity.dart';
import '../../domain/entities/participant_entity.dart';

// ── Data Sources ─────────────────────────────────────────────────────────────
final hiveEventDSProvider = Provider<HiveEventDataSource>(
  (_) => HiveEventDataSource(),
);

final hiveParticipantDSProvider = Provider<HiveParticipantDataSource>(
  (_) => HiveParticipantDataSource(),
);

final hiveCheckinDSProvider = Provider<HiveCheckinDataSource>(
  (_) => HiveCheckinDataSource(),
);

// ── Repositories ──────────────────────────────────────────────────────────────
final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepositoryImpl(local: ref.watch(hiveEventDSProvider));
});

final participantRepositoryProvider = Provider<ParticipantRepository>((ref) {
  return ParticipantRepositoryImpl(local: ref.watch(hiveParticipantDSProvider));
});

final checkinRepositoryProvider = Provider<CheckinRepository>((ref) {
  return CheckinRepositoryImpl(local: ref.watch(hiveCheckinDSProvider));
});

// ── Use Cases ─────────────────────────────────────────────────────────────────
final manageEventUseCaseProvider = Provider<ManageEventUseCase>((ref) {
  return ManageEventUseCase(eventRepo: ref.watch(eventRepositoryProvider));
});

final processCheckinUseCaseProvider = Provider<ProcessCheckinUseCase>((ref) {
  return ProcessCheckinUseCase(
    participantRepo: ref.watch(participantRepositoryProvider),
    checkinRepo: ref.watch(checkinRepositoryProvider),
    eventRepo: ref.watch(eventRepositoryProvider),
  );
});

// ── State Notifiers ───────────────────────────────────────────────────────────

// Events list
final eventsProvider = StateNotifierProvider<EventsNotifier, AsyncValue<List<EventEntity>>>(
  (ref) => EventsNotifier(ref.watch(manageEventUseCaseProvider)),
);

class EventsNotifier extends StateNotifier<AsyncValue<List<EventEntity>>> {
  final ManageEventUseCase _useCase;

  EventsNotifier(this._useCase) : super(const AsyncLoading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncLoading();
    try {
      final events = await _useCase.getAllEvents();
      state = AsyncData(events);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }

  Future<void> create({
    required String name,
    required String description,
    required String venue,
    required String organizerName,
    required DateTime startTime,
    required DateTime endTime,
    required int maxCapacity,
  }) async {
    await _useCase.createEvent(
      name: name,
      description: description,
      venue: venue,
      organizerName: organizerName,
      startTime: startTime,
      endTime: endTime,
      maxCapacity: maxCapacity,
    );
    await load();
  }

  Future<void> activate(String id) async {
    await _useCase.activateEvent(id);
    await load();
  }

  Future<void> complete(String id) async {
    await _useCase.completeEvent(id);
    await load();
  }

  Future<void> delete(String id) async {
    await _useCase.deleteEvent(id);
    await load();
  }
}

// Selected event
final selectedEventIdProvider = StateProvider<String?>((ref) => null);

final selectedEventProvider = FutureProvider.family<EventEntity?, String>((ref, id) {
  return ref.watch(manageEventUseCaseProvider).getEvent(id);
});

// Checkin logs stream for real-time dashboard
final checkinLogsStreamProvider =
    StreamProvider.family<List<CheckinLogEntity>, String>((ref, eventId) {
  return ref.watch(checkinRepositoryProvider).watchLogs(eventId);
});

// Participants list
final participantsProvider =
    FutureProvider.family<List<ParticipantEntity>, String>((ref, eventId) {
  return ref.watch(participantRepositoryProvider).getParticipantsByEvent(eventId);
});

// Search query
final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredParticipantsProvider =
    FutureProvider.family<List<ParticipantEntity>, String>((ref, eventId) {
  final query = ref.watch(searchQueryProvider);
  final repo = ref.watch(participantRepositoryProvider);
  if (query.isEmpty) return repo.getParticipantsByEvent(eventId);
  return repo.searchParticipants(query, eventId);
});

// Checkin outcome state
final checkinOutcomeProvider = StateProvider<CheckinOutcome?>((ref) => null);
