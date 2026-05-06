// lib/data/repositories/checkin_repository_impl.dart
import '../../domain/entities/checkin_log_entity.dart';
import '../../domain/repositories/checkin_repository.dart';
import '../datasources/local/hive_checkin_datasource.dart';
import '../models/checkin_log_model.dart';

class CheckinRepositoryImpl implements CheckinRepository {
  final HiveCheckinDataSource _local;

  CheckinRepositoryImpl({required HiveCheckinDataSource local}) : _local = local;

  @override
  Future<List<CheckinLogEntity>> getLogsForEvent(String eventId) async {
    return _local.getByEvent(eventId).map((m) => m.toEntity()).toList();
  }

  @override
  Future<CheckinLogEntity> addLog(CheckinLogEntity log) async {
    final model = CheckinLogModel.fromEntity(log);
    await _local.addLog(model);
    return model.toEntity();
  }

  @override
  Future<List<CheckinLogEntity>> getUnsyncedLogs() async {
    return _local.getUnsynced().map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> markLogsSynced(List<String> logIds) async {
    await _local.markSynced(logIds);
  }

  @override
  Future<List<CheckinLogEntity>> searchLogs(String query, String eventId) async {
    return _local.search(query, eventId).map((m) => m.toEntity()).toList();
  }

  @override
  Stream<List<CheckinLogEntity>> watchLogs(String eventId) {
    return _local.watchByEvent(eventId).map(
          (list) => list.map((m) => m.toEntity()).toList(),
        );
  }
}
