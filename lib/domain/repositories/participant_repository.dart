// lib/domain/repositories/participant_repository.dart
import '../entities/participant_entity.dart';

abstract class ParticipantRepository {
  Future<List<ParticipantEntity>> getParticipantsByEvent(String eventId);
  Future<ParticipantEntity?> getParticipantByQr(String qrCode);
  Future<ParticipantEntity?> getParticipantByStudentId(String studentId, String eventId);
  Future<ParticipantEntity?> getParticipantById(String id);
  Future<ParticipantEntity> addParticipant(ParticipantEntity participant);
  Future<ParticipantEntity> updateParticipant(ParticipantEntity participant);
  Future<List<ParticipantEntity>> searchParticipants(String query, String eventId);
  Future<ParticipantEntity> markCheckedIn(String participantId, String method);
  Future<int> getCheckedInCount(String eventId);
}
