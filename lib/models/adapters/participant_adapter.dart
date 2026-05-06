// lib/models/adapters/participant_adapter.dart
//
// Hive TypeAdapter for ParticipantModel (typeId: 1)
// Manually written — no build_runner required.
// IMPORTANT: Field indices here MUST match @HiveField indices in participant_model.dart

part of '../participant_model.dart';

class ParticipantModelAdapter extends TypeAdapter<ParticipantModel> {
  @override
  final int typeId = 1;

  @override
  ParticipantModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParticipantModel(
      id:            fields[0]  as String,
      name:          fields[1]  as String,
      qrCode:        fields[2]  as String,
      isCheckedIn:   fields[3]  as bool? ?? false,
      checkInTime:   fields[4]  as DateTime?,
      eventId:       fields[5]  as String,
      email:         fields[6]  as String?,
      phone:         fields[7]  as String?,
      studentId:     fields[8]  as String,
      department:    fields[9]  as String?,
      checkInMethod: fields[10] as String?,
      registeredAt:  fields[11] as DateTime,
      isSynced:      fields[12] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, ParticipantModel obj) {
    writer.writeByte(13); // total number of fields
    writer
      ..writeByte(0)  ..write(obj.id)
      ..writeByte(1)  ..write(obj.name)
      ..writeByte(2)  ..write(obj.qrCode)
      ..writeByte(3)  ..write(obj.isCheckedIn)
      ..writeByte(4)  ..write(obj.checkInTime)
      ..writeByte(5)  ..write(obj.eventId)
      ..writeByte(6)  ..write(obj.email)
      ..writeByte(7)  ..write(obj.phone)
      ..writeByte(8)  ..write(obj.studentId)
      ..writeByte(9)  ..write(obj.department)
      ..writeByte(10) ..write(obj.checkInMethod)
      ..writeByte(11) ..write(obj.registeredAt)
      ..writeByte(12) ..write(obj.isSynced);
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
