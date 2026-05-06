// lib/data/models/checkin_log_model.g.dart
// MANUALLY WRITTEN

import 'package:hive/hive.dart';
import 'checkin_log_model.dart';

class CheckinLogModelAdapter extends TypeAdapter<CheckinLogModel> {
  @override
  final int typeId = 2;

  @override
  CheckinLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CheckinLogModel(
      id: fields[0] as String,
      eventId: fields[1] as String,
      participantId: fields[2] as String,
      participantName: fields[3] as String,
      studentId: fields[4] as String,
      method: fields[5] as String,
      timestamp: fields[6] as DateTime,
      isDuplicate: fields[7] as bool,
      isSynced: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, CheckinLogModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.eventId)
      ..writeByte(2)
      ..write(obj.participantId)
      ..writeByte(3)
      ..write(obj.participantName)
      ..writeByte(4)
      ..write(obj.studentId)
      ..writeByte(5)
      ..write(obj.method)
      ..writeByte(6)
      ..write(obj.timestamp)
      ..writeByte(7)
      ..write(obj.isDuplicate)
      ..writeByte(8)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckinLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
