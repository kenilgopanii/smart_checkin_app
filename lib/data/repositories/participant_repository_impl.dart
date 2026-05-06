// lib/data/repositories/participant_repository_impl.dart
import '../../domain/entities/participant_entity.dart';
import '../../domain/repositories/participant_repository.dart';
import '../datasources/local/hive_participant_datasource.dart';
import '../models/participant_model.dart';

class ParticipantRepositoryImpl implements ParticipantRepository {
  final HiveParticipantDataSource _local;

  ParticipantRepositoryImpl({required HiveParticipantDataSource local})
      : _local = local;

  @override
  Future<List<ParticipantEntity>> getParticipantsByEvent(String eventId) async {
    return _local.getByEvent(eventId).map((m) => m.toEntity()).toList();
  }

  @override
  Future<ParticipantEntity?> getParticipantByQr(String qrCode) async {
    return _local.getByQr(qrCode)?.toEntity();
  }

  @override
  Future<ParticipantEntity?> getParticipantByStudentId(String studentId, String eventId) async {
    return _local.getByStudentId(studentId, eventId)?.toEntity();
  }

  @override
  Future<ParticipantEntity?> getParticipantById(String id) async {
    return _local.getById(id)?.toEntity();
  }

  @override
  Future<ParticipantEntity> addParticipant(ParticipantEntity participant) async {
    final model = ParticipantModel.fromEntity(participant);
    await _local.saveParticipant(model);
    return model.toEntity();
  }

  @override
  Future<ParticipantEntity> updateParticipant(ParticipantEntity participant) async {
    final model = ParticipantModel.fromEntity(participant);
    await _local.saveParticipant(model);
    return model.toEntity();
  }

  @override
  Future<List<ParticipantEntity>> searchParticipants(String query, String eventId) async {
    return _local.search(query, eventId).map((m) => m.toEntity()).toList();
  }

  @override
  Future<ParticipantEntity> markCheckedIn(String participantId, String method) async {
    final model = await _local.markCheckedIn(participantId, method);
    return model.toEntity();
  }

  @override
  Future<int> getCheckedInCount(String eventId) async {
    return _local.getCheckedInCount(eventId);
  }
}
