// lib/domain/usecases/checkin/process_checkin_usecase.dart
import '../../entities/participant_entity.dart';
import '../../entities/checkin_log_entity.dart';
import '../../entities/event_entity.dart';
import '../../repositories/participant_repository.dart';
import '../../repositories/checkin_repository.dart';
import '../../repositories/event_repository.dart';
import '../../../core/errors/failures.dart';
import 'package:uuid/uuid.dart';

enum CheckinResult { success, duplicate, notFound, capacityFull, eventNotActive }

class CheckinOutcome {
  final CheckinResult result;
  final ParticipantEntity? participant;
  final String message;

  const CheckinOutcome({
    required this.result,
    this.participant,
    required this.message,
  });
}

class ProcessCheckinUseCase {
  final ParticipantRepository _participantRepo;
  final CheckinRepository _checkinRepo;
  final EventRepository _eventRepo;
  final Uuid _uuid = const Uuid();

  ProcessCheckinUseCase({
    required ParticipantRepository participantRepo,
    required CheckinRepository checkinRepo,
    required EventRepository eventRepo,
  })  : _participantRepo = participantRepo,
        _checkinRepo = checkinRepo,
        _eventRepo = eventRepo;

  Future<CheckinOutcome> byQr(String qrCode, String eventId) async {
    return _process(
      eventId: eventId,
      method: 'qr',
      finder: () => _participantRepo.getParticipantByQr(qrCode),
    );
  }

  Future<CheckinOutcome> byStudentId(String studentId, String eventId) async {
    return _process(
      eventId: eventId,
      method: 'manual',
      finder: () => _participantRepo.getParticipantByStudentId(studentId, eventId),
    );
  }

  Future<CheckinOutcome> _process({
    required String eventId,
    required String method,
    required Future<ParticipantEntity?> Function() finder,
  }) async {
    // 1. Validate event
    final event = await _eventRepo.getEventById(eventId);
    if (event == null) {
      return const CheckinOutcome(result: CheckinResult.notFound, message: 'Event not found.');
    }
    if (!event.isActive) {
      return const CheckinOutcome(result: CheckinResult.eventNotActive, message: 'Event is not active.');
    }

    // 2. Check capacity
    if (event.isFull) {
      return const CheckinOutcome(
          result: CheckinResult.capacityFull,
          message: 'Maximum capacity reached. No more check-ins allowed.');
    }

    // 3. Find participant
    final participant = await finder();
    if (participant == null) {
      return const CheckinOutcome(result: CheckinResult.notFound, message: 'Participant not registered for this event.');
    }

    // 4. Duplicate check
    if (participant.isCheckedIn) {
      await _logCheckin(participant, eventId, method, isDuplicate: true);
      return CheckinOutcome(
        result: CheckinResult.duplicate,
        participant: participant,
        message: '⚠️ ${participant.name} is already checked in.',
      );
    }

    // 5. Mark checked in
    final updated = await _participantRepo.markCheckedIn(participant.id, method);
    await _eventRepo.incrementCheckinCount(eventId);
    await _logCheckin(updated, eventId, method, isDuplicate: false);

    return CheckinOutcome(
      result: CheckinResult.success,
      participant: updated,
      message: '✅ Welcome, ${updated.name}!',
    );
  }

  Future<void> _logCheckin(
    ParticipantEntity p,
    String eventId,
    String method, {
    required bool isDuplicate,
  }) async {
    final log = CheckinLogEntity(
      id: _uuid.v4(),
      eventId: eventId,
      participantId: p.id,
      participantName: p.name,
      studentId: p.studentId,
      method: method,
      timestamp: DateTime.now(),
      isDuplicate: isDuplicate,
      isSynced: false,
    );
    await _checkinRepo.addLog(log);
  }
}
