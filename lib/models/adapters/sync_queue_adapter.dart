// lib/models/adapters/sync_queue_adapter.dart
//
// Hive TypeAdapter for SyncQueueModel (typeId: 3)
// Manually written — no build_runner required.
// IMPORTANT: Field indices here MUST match @HiveField indices in sync_queue_model.dart

part of '../sync_queue_model.dart';

class SyncQueueModelAdapter extends TypeAdapter<SyncQueueModel> {
  @override
  final int typeId = 3;

  @override
  SyncQueueModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SyncQueueModel(
      id:            fields[0] as String,
      actionType:    fields[1] as String,
      payload:       fields[2] as String,
      syncStatus:    fields[3] as String? ?? 'pending',
      entityType:    fields[4] as String,
      entityId:      fields[5] as String,
      createdAt:     fields[6] as DateTime,
      lastAttemptAt: fields[7] as DateTime?,
      retryCount:    fields[8] as int? ?? 0,
      errorMessage:  fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SyncQueueModel obj) {
    writer.writeByte(10); // total number of fields
    writer
      ..writeByte(0) ..write(obj.id)
      ..writeByte(1) ..write(obj.actionType)
      ..writeByte(2) ..write(obj.payload)
      ..writeByte(3) ..write(obj.syncStatus)
      ..writeByte(4) ..write(obj.entityType)
      ..writeByte(5) ..write(obj.entityId)
      ..writeByte(6) ..write(obj.createdAt)
      ..writeByte(7) ..write(obj.lastAttemptAt)
      ..writeByte(8) ..write(obj.retryCount)
      ..writeByte(9) ..write(obj.errorMessage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncQueueModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
