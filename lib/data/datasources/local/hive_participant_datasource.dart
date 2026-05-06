// lib/data/datasources/local/hive_participant_datasource.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/participant_model.dart';
import '../../../core/constants/app_constants.dart';


class HiveParticipantDataSource {
  Box<ParticipantModel> get _box =>
      Hive.box<ParticipantModel>(AppConstants.participantsBox);

  List<ParticipantModel> getByEvent(String eventId) {
    return _box.values.where((p) => p.eventId == eventId).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  ParticipantModel? getByQr(String qrCode) {
    try {
      return _box.values.firstWhere((p) => p.qrCode == qrCode);
    } catch (_) {
      return null;
    }
  }

  ParticipantModel? getByStudentId(String studentId, String eventId) {
    try {
      return _box.values
          .firstWhere((p) => p.studentId == studentId && p.eventId == eventId);
    } catch (_) {
      return null;
    }
  }

  ParticipantModel? getById(String id) {
    try {
      return _box.values.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveParticipant(ParticipantModel model) async {
    await _box.put(model.id, model);
  }

  List<ParticipantModel> search(String query, String eventId) {
    final q = query.toLowerCase();
    return _box.values
        .where((p) =>
            p.eventId == eventId &&
            (p.name.toLowerCase().contains(q) ||
                p.studentId.toLowerCase().contains(q) ||
                p.email.toLowerCase().contains(q) ||
                p.department.toLowerCase().contains(q)))
        .toList();
  }

  Future<ParticipantModel> markCheckedIn(String id, String method) async {
    final model = getById(id);
    if (model == null) throw Exception('Participant not found');
    model.isCheckedIn = true;
    model.checkinTime = DateTime.now();
    model.checkinMethod = method;
    await model.save();
    return model;
  }

  int getCheckedInCount(String eventId) {
    return _box.values.where((p) => p.eventId == eventId && p.isCheckedIn).length;
  }
}
