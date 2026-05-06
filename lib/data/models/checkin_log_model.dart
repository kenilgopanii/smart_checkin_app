// lib/data/models/checkin_log_model.dart
import 'package:hive/hive.dart';
import '../../domain/entities/checkin_log_entity.dart';
import '../../core/constants/app_constants.dart';

// Adapter is in checkin_log_model.g.dart (manually written)

@HiveType(typeId: AppConstants.checkinModelTypeId)
class CheckinLogModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String eventId;

  @HiveField(2)
  String participantId;

  @HiveField(3)
  String participantName;

  @HiveField(4)
  String studentId;

  @HiveField(5)
  String method;

  @HiveField(6)
  DateTime timestamp;

  @HiveField(7)
  bool isDuplicate;

  @HiveField(8)
  bool isSynced;

  CheckinLogModel({
    required this.id,
    required this.eventId,
    required this.participantId,
    required this.participantName,
    required this.studentId,
    required this.method,
    required this.timestamp,
    required this.isDuplicate,
    required this.isSynced,
  });

  factory CheckinLogModel.fromEntity(CheckinLogEntity e) => CheckinLogModel(
        id: e.id,
        eventId: e.eventId,
        participantId: e.participantId,
        participantName: e.participantName,
        studentId: e.studentId,
        method: e.method,
        timestamp: e.timestamp,
        isDuplicate: e.isDuplicate,
        isSynced: e.isSynced,
      );

  CheckinLogEntity toEntity() => CheckinLogEntity(
        id: id,
        eventId: eventId,
        participantId: participantId,
        participantName: participantName,
        studentId: studentId,
        method: method,
        timestamp: timestamp,
        isDuplicate: isDuplicate,
        isSynced: isSynced,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'eventId': eventId,
        'participantId': participantId,
        'participantName': participantName,
        'studentId': studentId,
        'method': method,
        'timestamp': timestamp.toIso8601String(),
        'isDuplicate': isDuplicate,
        'isSynced': isSynced,
      };

  factory CheckinLogModel.fromMap(Map<String, dynamic> m) => CheckinLogModel(
        id: m['id'],
        eventId: m['eventId'],
        participantId: m['participantId'],
        participantName: m['participantName'],
        studentId: m['studentId'],
        method: m['method'],
        timestamp: DateTime.parse(m['timestamp']),
        isDuplicate: m['isDuplicate'],
        isSynced: m['isSynced'],
      );
}
