// lib/modules/offline_sync/services/sync_service.dart
//
// PURPOSE: Orchestrates offline → cloud synchronisation.
//
// HOW IT WORKS:
//  1. When a write happens offline, a SyncItemModel is added to sync_queue_box
//  2. ConnectivityService streams connectivity changes
//  3. When online, SyncService drains the queue by replaying operations
//     against Firebase Firestore
//  4. Successfully synced items are removed from the queue
//  5. Failed items increment their retryCount (max 5 retries)

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/sync_item_model.dart';
import '../../../shared/constants/app_constants.dart';

class SyncService {
  final _uuid = const Uuid();

  Box get _syncBox => Hive.box(AppConstants.syncQueueBox);

  // ── Queue a pending operation ──────────────────────────────
  Future<void> enqueue({
    required String entityType,
    required String entityId,
    required String operation,
    required String payload,
  }) async {
    final item = SyncItemModel(
      id: _uuid.v4(),
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: payload,
      createdAt: DateTime.now(),
    );
    await _syncBox.put(item.id, item);
  }

  // ── Get pending items ─────────────────────────────────────
  List<SyncItemModel> getPending() {
    return _syncBox.values
        .whereType<SyncItemModel>()
        .where((i) => i.retryCount < 5)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  // ── Mark item as synced (remove from queue) ───────────────
  Future<void> markSynced(String id) => _syncBox.delete(id);

  // ── Increment retry on failure ────────────────────────────
  Future<void> incrementRetry(String id) async {
    final item = _syncBox.get(id) as SyncItemModel?;
    if (item != null) {
      item.retryCount += 1;
      await item.save();
    }
  }

  // ── Check connectivity before attempting sync ─────────────
  Future<bool> isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result.isNotEmpty && !result.contains(ConnectivityResult.none);
  }

  // ── Drain the queue (call when connectivity restored) ──────
  // In a real app this would call FirebaseFirestore — stubbed here.
  Future<SyncResult> syncAll() async {
    if (!await isOnline()) {
      return SyncResult(synced: 0, failed: 0, message: 'No internet connection');
    }

    final pending = getPending();
    int synced = 0;
    int failed = 0;

    for (final item in pending) {
      try {
        // TODO: Replace stub with actual Firebase call:
        // await _firestore.collection(item.entityType).doc(item.entityId)
        //     .set(jsonDecode(item.payload));
        await Future.delayed(const Duration(milliseconds: 50)); // stub
        await markSynced(item.id);
        synced++;
      } catch (_) {
        await incrementRetry(item.id);
        failed++;
      }
    }

    return SyncResult(
      synced: synced,
      failed: failed,
      message: 'Synced $synced item(s), $failed failed',
    );
  }
}

class SyncResult {
  final int synced;
  final int failed;
  final String message;
  SyncResult({required this.synced, required this.failed, required this.message});
}
