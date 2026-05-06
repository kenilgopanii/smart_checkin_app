// lib/data/models/participant_model.dart
import 'package:hive/hive.dart';
import '../../domain/entities/participant_entity.dart';
import '../../core/constants/app_constants.dart';

// Adapter is in participant_model.g.dart (manually written)

@HiveType(typeId: AppConstants.participantModelTypeId)
class ParticipantModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String eventId;

  @HiveField(2)
  String name;

  @HiveField(3)
  String email;

  @HiveField(4)
  String phone;

  @HiveField(5)
  String studentId;

  @HiveField(6)
  String department;

  @HiveField(7)
  String qrCode;

  @HiveField(8)
  bool isCheckedIn;

  @HiveField(9)
  DateTime? checkinTime;

  @HiveField(10)
  String? checkinMethod;

  @HiveField(11)
  bool isOfflineRegistered;

  @HiveField(12)
  DateTime createdAt;

  ParticipantModel({
    required this.id,
    required this.eventId,
    required this.name,
    required this.email,
    required this.phone,
    required this.studentId,
    required this.department,
    required this.qrCode,
    required this.isCheckedIn,
    this.checkinTime,
    this.checkinMethod,
    required this.isOfflineRegistered,
    required this.createdAt,
  });

  factory ParticipantModel.fromEntity(ParticipantEntity e) => ParticipantModel(
        id: e.id,
        eventId: e.eventId,
        name: e.name,
        email: e.email,
        phone: e.phone,
        studentId: e.studentId,
        department: e.department,
        qrCode: e.qrCode,
        isCheckedIn: e.isCheckedIn,
        checkinTime: e.checkinTime,
        checkinMethod: e.checkinMethod,
        isOfflineRegistered: e.isOfflineRegistered,
        createdAt: e.createdAt,
      );

  ParticipantEntity toEntity() => ParticipantEntity(
        id: id,
        eventId: eventId,
        name: name,
        email: email,
        phone: phone,
        studentId: studentId,
        department: department,
        qrCode: qrCode,
        isCheckedIn: isCheckedIn,
        checkinTime: checkinTime,
        checkinMethod: checkinMethod,
        isOfflineRegistered: isOfflineRegistered,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'eventId': eventId,
        'name': name,
        'email': email,
        'phone': phone,
        'studentId': studentId,
        'department': department,
        'qrCode': qrCode,
        'isCheckedIn': isCheckedIn,
        'checkinTime': checkinTime?.toIso8601String(),
        'checkinMethod': checkinMethod,
        'isOfflineRegistered': isOfflineRegistered,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ParticipantModel.fromMap(Map<String, dynamic> m) => ParticipantModel(
        id: m['id'],
        eventId: m['eventId'],
        name: m['name'],
        email: m['email'],
        phone: m['phone'],
        studentId: m['studentId'],
        department: m['department'],
        qrCode: m['qrCode'],
        isCheckedIn: m['isCheckedIn'],
        checkinTime: m['checkinTime'] != null ? DateTime.parse(m['checkinTime']) : null,
        checkinMethod: m['checkinMethod'],
        isOfflineRegistered: m['isOfflineRegistered'],
        createdAt: DateTime.parse(m['createdAt']),
      );
}
