// lib/modules/offline_sync/models/sync_item_model.dart
//
// PURPOSE: Represents a single pending sync operation stored locally
// when the device is offline. Each item has an entity type, operation
// type, and the full JSON payload to replay when connectivity returns.

import 'package:hive/hive.dart';

part 'sync_item_model.g.dart';

@HiveType(typeId: 3)
class SyncItemModel extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String entityType;  // 'event' | 'participant' | 'checkin'
  @HiveField(2) String entityId;
  @HiveField(3) String operation;   // 'create' | 'update' | 'delete'
  @HiveField(4) String payload;     // JSON-encoded entity
  @HiveField(5) DateTime createdAt;
  @HiveField(6) int retryCount;

  SyncItemModel({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.createdAt,
    this.retryCount = 0,
  });
}
