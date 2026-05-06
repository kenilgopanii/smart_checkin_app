// lib/domain/entities/checkin_log_entity.dart

class CheckinLogEntity {
  final String id;
  final String eventId;
  final String participantId;
  final String participantName;
  final String studentId;
  final String method; // 'qr' | 'manual'
  final DateTime timestamp;
  final bool isDuplicate;
  final bool isSynced;

  const CheckinLogEntity({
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

  CheckinLogEntity copyWith({
    String? id,
    String? eventId,
    String? participantId,
    String? participantName,
    String? studentId,
    String? method,
    DateTime? timestamp,
    bool? isDuplicate,
    bool? isSynced,
  }) {
    return CheckinLogEntity(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      participantId: participantId ?? this.participantId,
      participantName: participantName ?? this.participantName,
      studentId: studentId ?? this.studentId,
      method: method ?? this.method,
      timestamp: timestamp ?? this.timestamp,
      isDuplicate: isDuplicate ?? this.isDuplicate,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
