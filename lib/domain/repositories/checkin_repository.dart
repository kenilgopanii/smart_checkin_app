// lib/domain/repositories/checkin_repository.dart
import '../entities/checkin_log_entity.dart';

abstract class CheckinRepository {
  Future<List<CheckinLogEntity>> getLogsForEvent(String eventId);
  Future<CheckinLogEntity> addLog(CheckinLogEntity log);
  Future<List<CheckinLogEntity>> getUnsyncedLogs();
  Future<void> markLogsSynced(List<String> logIds);
  Future<List<CheckinLogEntity>> searchLogs(String query, String eventId);
  Stream<List<CheckinLogEntity>> watchLogs(String eventId);
}
