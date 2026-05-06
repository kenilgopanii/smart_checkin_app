// lib/domain/entities/participant_entity.dart

class ParticipantEntity {
  final String id;
  final String eventId;
  final String name;
  final String email;
  final String phone;
  final String studentId;   // or employee ID
  final String department;
  final String qrCode;      // unique QR payload
  final bool isCheckedIn;
  final DateTime? checkinTime;
  final String? checkinMethod; // 'qr' | 'manual'
  final bool isOfflineRegistered;
  final DateTime createdAt;

  const ParticipantEntity({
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

  ParticipantEntity copyWith({
    String? id,
    String? eventId,
    String? name,
    String? email,
    String? phone,
    String? studentId,
    String? department,
    String? qrCode,
    bool? isCheckedIn,
    DateTime? checkinTime,
    String? checkinMethod,
    bool? isOfflineRegistered,
    DateTime? createdAt,
  }) {
    return ParticipantEntity(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      studentId: studentId ?? this.studentId,
      department: department ?? this.department,
      qrCode: qrCode ?? this.qrCode,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      checkinTime: checkinTime ?? this.checkinTime,
      checkinMethod: checkinMethod ?? this.checkinMethod,
      isOfflineRegistered: isOfflineRegistered ?? this.isOfflineRegistered,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
