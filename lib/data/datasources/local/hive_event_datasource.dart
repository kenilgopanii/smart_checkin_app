// lib/data/datasources/local/hive_event_datasource.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/event_model.dart';
import '../../../core/constants/app_constants.dart';


class HiveEventDataSource {
  Box<EventModel> get _box => Hive.box<EventModel>(AppConstants.eventsBox);

  List<EventModel> getAllEvents() {
    return _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  EventModel? getEventById(String id) {
    try {
      return _box.values.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveEvent(EventModel model) async {
    await _box.put(model.id, model);
  }

  Future<void> deleteEvent(String id) async {
    await _box.delete(id);
  }

  List<EventModel> getActiveEvents() {
    return _box.values.where((e) => e.status == 'active').toList();
  }

  Future<void> incrementCheckinCount(String eventId) async {
    final model = getEventById(eventId);
    if (model != null) {
      model.checkedInCount += 1;
      await model.save();
    }
  }

  Stream<EventModel?> watchEvent(String id) async* {
    yield getEventById(id);
    await for (final _ in _box.watch()) {
      yield getEventById(id);
    }
  }
}
