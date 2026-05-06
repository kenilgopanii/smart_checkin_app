// lib/features/participants/models/participant_model.dart
//
// PURPOSE: Feature-local Hive model for a registered participant.
// Each participant belongs to exactly one event via eventId.
// qrCode is the unique scan payload stored in their QR ticket.

import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class ParticipantModel extends HiveObject {
  @HiveField(0)  String id;
  @HiveField(1)  String eventId;
  @HiveField(2)  String name;
  @HiveField(3)  String email;
  @HiveField(4)  String phone;
  @HiveField(5)  String studentId;
  @HiveField(6)  String department;
  @HiveField(7)  String qrCode;         // unique payload for QR ticket
  @HiveField(8)  bool   isCheckedIn;
  @HiveField(9)  DateTime? checkinTime;
  @HiveField(10) String?   checkinMethod; // 'qr' | 'manual'
  @HiveField(11) DateTime  createdAt;

  ParticipantModel({
    required this.id, required this.eventId, required this.name,
    required this.email, required this.phone, required this.studentId,
    required this.department, required this.qrCode,
    this.isCheckedIn = false, this.checkinTime, this.checkinMethod,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'eventId': eventId, 'name': name, 'email': email,
    'phone': phone, 'studentId': studentId, 'department': department,
    'qrCode': qrCode, 'isCheckedIn': isCheckedIn,
    'checkinTime': checkinTime?.toIso8601String(),
    'checkinMethod': checkinMethod, 'createdAt': createdAt.toIso8601String(),
  };
}
