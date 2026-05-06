// lib/models/adapters/checkin_log_adapter.dart
//
// Hive TypeAdapter for CheckInLogModel (typeId: 2)
// Manually written — no build_runner required.
// IMPORTANT: Field indices here MUST match @HiveField indices in checkin_log_model.dart

part of '../checkin_log_model.dart';

class CheckInLogModelAdapter extends TypeAdapter<CheckInLogModel> {
  @override
  final int typeId = 2;

  @override
  CheckInLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CheckInLogModel(
      id:              fields[0] as String,
      participantId:   fields[1] as String,
      eventId:         fields[2] as String,
      timestamp:       fields[3] as DateTime,
      status:          fields[4] as String,
      participantName: fields[5] as String?,
      studentId:       fields[6] as String?,
      method:          fields[7] as String? ?? 'manual',
      isSynced:        fields[8] as bool? ?? false,
      notes:           fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CheckInLogModel obj) {
    writer.writeByte(10); // total number of fields
    writer
      ..writeByte(0) ..write(obj.id)
      ..writeByte(1) ..write(obj.participantId)
      ..writeByte(2) ..write(obj.eventId)
      ..writeByte(3) ..write(obj.timestamp)
      ..writeByte(4) ..write(obj.status)
      ..writeByte(5) ..write(obj.participantName)
      ..writeByte(6) ..write(obj.studentId)
      ..writeByte(7) ..write(obj.method)
      ..writeByte(8) ..write(obj.isSynced)
      ..writeByte(9) ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckInLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
