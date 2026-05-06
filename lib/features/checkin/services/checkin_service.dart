// lib/features/checkin/services/checkin_service.dart
//
// PURPOSE: Core check-in business logic.
//
// ALGORITHM (per check-in attempt):
//   1. Validate event exists and is active
//   2. Check event capacity (hard block if full)
//   3. Find participant by QR payload OR student ID
//   4. Check for duplicate (participant.isCheckedIn == true)
//   5. If all pass: mark checked-in, increment event count, log entry
//
// This service is the single location where all 4 validation rules live.
// Never put check-in logic in widgets.

import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../events/services/event_service.dart';
import '../../participants/models/participant_model.dart';
import '../../logs/models/checkin_log_model.dart';
import '../../../shared/constants/app_constants.dart';

enum CheckinOutcomeType { success, duplicate, notFound, capacityFull, eventNotActive }

class CheckinOutcome {
  final CheckinOutcomeType type;
  final ParticipantModel? participant;
  final String message;
  const CheckinOutcome({required this.type, this.participant, required this.message});

  bool get isSuccess => type == CheckinOutcomeType.success;
}

class CheckinService {
  final EventService _eventService;
  final _uuid = const Uuid();

  CheckinService({required EventService eventService})
      : _eventService = eventService;

  Box<ParticipantModel> get _participants =>
      Hive.box<ParticipantModel>(AppConstants.participantsBox);

  Box<CheckinLogModel> get _logs =>
      Hive.box<CheckinLogModel>(AppConstants.checkinsBox);

  // ── Entry point: QR scan ─────────────────────────────────────
  Future<CheckinOutcome> byQr(String qrCode, String eventId) {
    return _process(
      eventId: eventId, method: 'qr',
      finder: () {
        try { return _participants.values.firstWhere((p) => p.qrCode == qrCode); }
        catch (_) { return null; }
      },
    );
  }

  // ── Entry point: Manual ID ────────────────────────────────────
  Future<CheckinOutcome> byStudentId(String studentId, String eventId) {
    return _process(
      eventId: eventId, method: 'manual',
      finder: () {
        try {
          return _participants.values.firstWhere(
              (p) => p.studentId == studentId && p.eventId == eventId);
        } catch (_) { return null; }
      },
    );
  }

  // ── Core logic ────────────────────────────────────────────────
  Future<CheckinOutcome> _process({
    required String eventId,
    required String method,
    required ParticipantModel? Function() finder,
  }) async {
    // 1. Event exists?
    final event = _eventService.getById(eventId);
    if (event == null) {
      return const CheckinOutcome(type: CheckinOutcomeType.notFound, message: 'Event not found.');
    }
    // 2. Event active?
    if (!event.isActive) {
      return const CheckinOutcome(type: CheckinOutcomeType.eventNotActive, message: 'Event is not currently active.');
    }
    // 3. Capacity?
    if (event.isFull) {
      return const CheckinOutcome(type: CheckinOutcomeType.capacityFull, message: 'Maximum capacity reached.');
    }
    // 4. Find participant
    final participant = finder();
    if (participant == null) {
      return const CheckinOutcome(type: CheckinOutcomeType.notFound, message: 'Participant not found for this event.');
    }
    // 5. Duplicate?
    if (participant.isCheckedIn) {
      await _addLog(participant, eventId, method, isDuplicate: true);
      return CheckinOutcome(
        type: CheckinOutcomeType.duplicate,
        participant: participant,
        message: '${participant.name} is already checked in.',
      );
    }
    // 6. Success path
    participant.isCheckedIn   = true;
    participant.checkinTime   = DateTime.now();
    participant.checkinMethod = method;
    await participant.save();
    await _eventService.incrementCount(eventId);
    await _addLog(participant, eventId, method, isDuplicate: false);

    return CheckinOutcome(
      type: CheckinOutcomeType.success,
      participant: participant,
      message: 'Welcome, ${participant.name}!',
    );
  }

  Future<void> _addLog(
    ParticipantModel p, String eventId, String method, {required bool isDuplicate,}
  ) async {
    final log = CheckinLogModel(
      id: _uuid.v4(), eventId: eventId,
      participantId: p.id, participantName: p.name, studentId: p.studentId,
      method: method, timestamp: DateTime.now(),
      isDuplicate: isDuplicate, isSynced: false,
    );
    await _logs.put(log.id, log);
  }
}
