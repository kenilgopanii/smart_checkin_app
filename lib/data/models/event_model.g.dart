// lib/data/models/event_model.g.dart
// MANUALLY WRITTEN - Replace with build_runner output after:
// flutter pub add dev:hive_generator build_runner
// flutter pub run build_runner build

import 'package:hive/hive.dart';
import 'event_model.dart';

class EventModelAdapter extends TypeAdapter<EventModel> {
  @override
  final int typeId = 0;

  @override
  EventModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventModel(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String,
      venue: fields[3] as String,
      organizerName: fields[4] as String,
      startTime: fields[5] as DateTime,
      endTime: fields[6] as DateTime,
      maxCapacity: fields[7] as int,
      checkedInCount: fields[8] as int,
      status: fields[9] as String,
      isOfflineCreated: fields[10] as bool,
      createdAt: fields[11] as DateTime,
      firebaseId: fields[12] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, EventModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.venue)
      ..writeByte(4)
      ..write(obj.organizerName)
      ..writeByte(5)
      ..write(obj.startTime)
      ..writeByte(6)
      ..write(obj.endTime)
      ..writeByte(7)
      ..write(obj.maxCapacity)
      ..writeByte(8)
      ..write(obj.checkedInCount)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.isOfflineCreated)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.firebaseId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
