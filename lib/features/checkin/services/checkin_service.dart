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

  Box get _participants => Hive.box(AppConstants.participantsBox);
  Box get _logs => Hive.box(AppConstants.checkinsBox);

  // --- Entry point: QR scan ------------------------------------------
  Future<CheckinOutcome> byQr(String qrCode, String eventId) {
    return _process(
      eventId: eventId, method: 'qr',
      finder: () {
        try { 
          final match = _participants.values.cast<Map>().firstWhere((p) => p['qrCode'] == qrCode);
          return ParticipantModel.fromMap(Map<String, dynamic>.from(match));
        } catch (_) { return null; }
      },
    );
  }

  // --- Entry point: Manual ID ----------------------------------------
  Future<CheckinOutcome> byStudentId(String studentId, String eventId) {
    return _process(
      eventId: eventId, method: 'manual',
      finder: () {
        try {
          final match = _participants.values.cast<Map>().firstWhere(
              (p) => p['studentId'] == studentId && p['eventId'] == eventId);
          return ParticipantModel.fromMap(Map<String, dynamic>.from(match));
        } catch (_) { return null; }
      },
    );
  }

  // --- Core logic ----------------------------------------------------
  Future<CheckinOutcome> _process({
    required String eventId,
    required String method,
    required ParticipantModel? Function() finder,
  }) async {
    final event = _eventService.getById(eventId);
    if (event == null) {
      return const CheckinOutcome(type: CheckinOutcomeType.notFound, message: 'Event not found.');
    }
    if (!event.isActive) {
      return const CheckinOutcome(type: CheckinOutcomeType.eventNotActive, message: 'Event is not currently active.');
    }
    if (event.isFull) {
      return const CheckinOutcome(type: CheckinOutcomeType.capacityFull, message: 'Maximum capacity reached.');
    }
    
    final participant = finder();
    if (participant == null) {
      return const CheckinOutcome(type: CheckinOutcomeType.notFound, message: 'Participant not found for this event.');
    }
    
    if (participant.isCheckedIn) {
      await _addLog(participant, eventId, method, isDuplicate: true);
      return CheckinOutcome(
        type: CheckinOutcomeType.duplicate,
        participant: participant,
        message: '\ is already checked in.',
      );
    }
    
    participant.isCheckedIn = true;
    participant.checkinTime = DateTime.now();
    participant.checkinMethod = method;
    await _participants.put(participant.id, participant.toMap());
    
    await _eventService.incrementCount(eventId);
    await _addLog(participant, eventId, method, isDuplicate: false);

    return CheckinOutcome(
      type: CheckinOutcomeType.success,
      participant: participant,
      message: 'Welcome, \!',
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
    await _logs.put(log.id, log.toMap());
  }
}
