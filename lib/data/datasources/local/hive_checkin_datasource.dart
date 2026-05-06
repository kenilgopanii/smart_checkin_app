// lib/data/datasources/local/hive_checkin_datasource.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/checkin_log_model.dart';
import '../../../core/constants/app_constants.dart';


class HiveCheckinDataSource {
  Box<CheckinLogModel> get _box =>
      Hive.box<CheckinLogModel>(AppConstants.checkinsBox);

  List<CheckinLogModel> getByEvent(String eventId) {
    return _box.values.where((l) => l.eventId == eventId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> addLog(CheckinLogModel model) async {
    await _box.put(model.id, model);
  }

  List<CheckinLogModel> getUnsynced() {
    return _box.values.where((l) => !l.isSynced).toList();
  }

  Future<void> markSynced(List<String> ids) async {
    for (final id in ids) {
      final model = _box.get(id);
      if (model != null) {
        model.isSynced = true;
        await model.save();
      }
    }
  }

  List<CheckinLogModel> search(String query, String eventId) {
    final q = query.toLowerCase();
    return _box.values
        .where((l) =>
            l.eventId == eventId &&
            (l.participantName.toLowerCase().contains(q) ||
                l.studentId.toLowerCase().contains(q)))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Stream<List<CheckinLogModel>> watchByEvent(String eventId) async* {
    yield getByEvent(eventId);
    await for (final _ in _box.watch()) {
      yield getByEvent(eventId);
    }
  }
}
