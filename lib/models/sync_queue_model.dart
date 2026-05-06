// lib/models/sync_queue_model.dart
//
// Model: SyncQueue
// Hive TypeID: 3
// Represents a single pending operation that must be replayed
// against Firebase when the device comes back online.
//
// How the queue works:
//   1. Every offline write (create/update/delete) adds a SyncQueueModel
//   2. SyncService.syncAll() drains the queue in FIFO order
//   3. Success → remove entry; Failure → increment retryCount
//   4. After 5 failures → mark as 'failed' so the UI can alert the user

import 'package:hive/hive.dart';

part 'adapters/sync_queue_adapter.dart';

// ─────────────────────────────────────────────────────────────
// Enum: ActionType — what operation to replay
// ─────────────────────────────────────────────────────────────
enum ActionType { create, update, delete }

extension ActionTypeX on ActionType {
  String get label => name[0].toUpperCase() + name.substring(1);

  static ActionType fromString(String s) =>
      ActionType.values.firstWhere(
        (e) => e.name == s,
        orElse: () => ActionType.create,
      );
}

// ─────────────────────────────────────────────────────────────
// Enum: SyncStatus — lifecycle of a queued item
// ─────────────────────────────────────────────────────────────
enum SyncStatus { pending, inProgress, synced, failed }

extension SyncStatusX on SyncStatus {
  String get label => switch (this) {
    SyncStatus.pending    => 'Pending',
    SyncStatus.inProgress => 'In Progress',
    SyncStatus.synced     => 'Synced',
    SyncStatus.failed     => 'Failed',
  };

  bool get isPending => this == SyncStatus.pending;
  bool get isSynced  => this == SyncStatus.synced;
  bool get isFailed  => this == SyncStatus.failed;

  static SyncStatus fromString(String s) =>
      SyncStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => SyncStatus.pending,
      );
}

// ─────────────────────────────────────────────────────────────
// Model: SyncQueueModel
// ─────────────────────────────────────────────────────────────
@HiveType(typeId: 3)
class SyncQueueModel extends HiveObject {
  // ── Fields ─────────────────────────────────────────────────
  @HiveField(0)
  String id; // UUID v4 — unique queue entry ID

  @HiveField(1)
  String actionType; // ActionType.name — 'create' | 'update' | 'delete'

  @HiveField(2)
  String payload; // JSON-encoded entity data to send to Firebase

  @HiveField(3)
  String syncStatus; // SyncStatus.name

  @HiveField(4)
  String entityType; // 'event' | 'participant' | 'checkinLog'

  @HiveField(5)
  String entityId; // ID of the entity being synced

  @HiveField(6)
  DateTime createdAt; // When this queue entry was created

  @HiveField(7)
  DateTime? lastAttemptAt; // Last time sync was attempted

  @HiveField(8)
  int retryCount; // Number of failed sync attempts

  @HiveField(9)
  String? errorMessage; // Last error returned by Firebase

  // ── Constants ──────────────────────────────────────────────
  static const int maxRetries = 5;

  // ── Constructor ────────────────────────────────────────────
  SyncQueueModel({
    required this.id,
    required this.actionType,
    required this.payload,
    this.syncStatus = 'pending',
    required this.entityType,
    required this.entityId,
    required this.createdAt,
    this.lastAttemptAt,
    this.retryCount = 0,
    this.errorMessage,
  });

  // ── Computed properties ────────────────────────────────────
  ActionType get action   => ActionTypeX.fromString(actionType);
  SyncStatus get status   => SyncStatusX.fromString(syncStatus);
  bool get canRetry       => retryCount < maxRetries && !status.isSynced;
  bool get isExhausted    => retryCount >= maxRetries;

  // ── copyWith ───────────────────────────────────────────────
  SyncQueueModel copyWith({
    String? id,
    String? actionType,
    String? payload,
    String? syncStatus,
    String? entityType,
    String? entityId,
    DateTime? createdAt,
    DateTime? lastAttemptAt,
    int? retryCount,
    String? errorMessage,
  }) {
    return SyncQueueModel(
      id:             id             ?? this.id,
      actionType:     actionType     ?? this.actionType,
      payload:        payload        ?? this.payload,
      syncStatus:     syncStatus     ?? this.syncStatus,
      entityType:     entityType     ?? this.entityType,
      entityId:       entityId       ?? this.entityId,
      createdAt:      createdAt      ?? this.createdAt,
      lastAttemptAt:  lastAttemptAt  ?? this.lastAttemptAt,
      retryCount:     retryCount     ?? this.retryCount,
      errorMessage:   errorMessage   ?? this.errorMessage,
    );
  }

  // ── Convenience mutators (return new instances) ────────────
  /// Call when a sync attempt begins
  SyncQueueModel markInProgress() => copyWith(
    syncStatus: SyncStatus.inProgress.name,
    lastAttemptAt: DateTime.now(),
  );

  /// Call on successful Firebase write
  SyncQueueModel markSynced() => copyWith(
    syncStatus: SyncStatus.synced.name,
    lastAttemptAt: DateTime.now(),
    errorMessage: null,
  );

  /// Call when sync attempt fails; increments retryCount
  SyncQueueModel markFailed(String error) => copyWith(
    syncStatus: isExhausted
        ? SyncStatus.failed.name
        : SyncStatus.pending.name,
    retryCount: retryCount + 1,
    lastAttemptAt: DateTime.now(),
    errorMessage: error,
  );

  // ── toMap ──────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
    'id':             id,
    'actionType':     actionType,
    'payload':        payload,
    'syncStatus':     syncStatus,
    'entityType':     entityType,
    'entityId':       entityId,
    'createdAt':      createdAt.toIso8601String(),
    'lastAttemptAt':  lastAttemptAt?.toIso8601String(),
    'retryCount':     retryCount,
    'errorMessage':   errorMessage,
  };

  // ── fromMap ────────────────────────────────────────────────
  factory SyncQueueModel.fromMap(Map<String, dynamic> map) =>
      SyncQueueModel(
        id:            map['id']           as String,
        actionType:    map['actionType']   as String,
        payload:       map['payload']      as String,
        syncStatus:    map['syncStatus']   as String? ?? 'pending',
        entityType:    map['entityType']   as String,
        entityId:      map['entityId']     as String,
        createdAt:     DateTime.parse(map['createdAt'] as String),
        lastAttemptAt: map['lastAttemptAt'] != null
                           ? DateTime.parse(map['lastAttemptAt'] as String)
                           : null,
        retryCount:    map['retryCount']   as int? ?? 0,
        errorMessage:  map['errorMessage'] as String?,
      );

  // ── JSON helpers ───────────────────────────────────────────
  factory SyncQueueModel.fromJson(Map<String, dynamic> json) =>
      SyncQueueModel.fromMap(json);

  Map<String, dynamic> toJson() => toMap();

  // ── Factory: quick queue entry creation ───────────────────
  static SyncQueueModel create({
    required String id,
    required String action,     // ActionType.name
    required String entityType,
    required String entityId,
    required String payload,
  }) =>
      SyncQueueModel(
        id:         id,
        actionType: action,
        payload:    payload,
        entityType: entityType,
        entityId:   entityId,
        createdAt:  DateTime.now(),
      );

  // ── toString ───────────────────────────────────────────────
  @override
  String toString() =>
      'SyncQueueModel(id: $id, action: $actionType, entity: $entityType/$entityId, '
      'status: $syncStatus, retries: $retryCount)';

  // ── Equality ───────────────────────────────────────────────
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncQueueModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
