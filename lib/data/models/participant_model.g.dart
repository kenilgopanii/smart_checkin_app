// lib/data/models/participant_model.g.dart
// MANUALLY WRITTEN

import 'package:hive/hive.dart';
import 'participant_model.dart';

class ParticipantModelAdapter extends TypeAdapter<ParticipantModel> {
  @override
  final int typeId = 1;

  @override
  ParticipantModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParticipantModel(
      id: fields[0] as String,
      eventId: fields[1] as String,
      name: fields[2] as String,
      email: fields[3] as String,
      phone: fields[4] as String,
      studentId: fields[5] as String,
      department: fields[6] as String,
      qrCode: fields[7] as String,
      isCheckedIn: fields[8] as bool,
      checkinTime: fields[9] as DateTime?,
      checkinMethod: fields[10] as String?,
      isOfflineRegistered: fields[11] as bool,
      createdAt: fields[12] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ParticipantModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.eventId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.studentId)
      ..writeByte(6)
      ..write(obj.department)
      ..writeByte(7)
      ..write(obj.qrCode)
      ..writeByte(8)
      ..write(obj.isCheckedIn)
      ..writeByte(9)
      ..write(obj.checkinTime)
      ..writeByte(10)
      ..write(obj.checkinMethod)
      ..writeByte(11)
      ..write(obj.isOfflineRegistered)
      ..writeByte(12)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParticipantModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
