// lib/models/adapters/event_adapter.dart
//
// Hive TypeAdapter for EventModel (typeId: 0)
// Manually written — no build_runner required.
// IMPORTANT: Field indices here MUST match @HiveField indices in event_model.dart

part of '../event_model.dart';

class EventModelAdapter extends TypeAdapter<EventModel> {
  @override
  final int typeId = 0;

  @override
  EventModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventModel(
      id:             fields[0]  as String,
      eventName:      fields[1]  as String,
      eventDate:      fields[2]  as DateTime,
      maxCapacity:    fields[3]  as int,
      checkedInCount: fields[4]  as int? ?? 0,
      status:         fields[5]  as String? ?? 'upcoming',
      venue:          fields[6]  as String?,
      organizerName:  fields[7]  as String?,
      description:    fields[8]  as String?,
      createdAt:      fields[9]  as DateTime,
      updatedAt:      fields[10] as DateTime,
      isSynced:       fields[11] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, EventModel obj) {
    writer.writeByte(12); // total number of fields
    writer
      ..writeByte(0)  ..write(obj.id)
      ..writeByte(1)  ..write(obj.eventName)
      ..writeByte(2)  ..write(obj.eventDate)
      ..writeByte(3)  ..write(obj.maxCapacity)
      ..writeByte(4)  ..write(obj.checkedInCount)
      ..writeByte(5)  ..write(obj.status)
      ..writeByte(6)  ..write(obj.venue)
      ..writeByte(7)  ..write(obj.organizerName)
      ..writeByte(8)  ..write(obj.description)
      ..writeByte(9)  ..write(obj.createdAt)
      ..writeByte(10) ..write(obj.updatedAt)
      ..writeByte(11) ..write(obj.isSynced);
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
