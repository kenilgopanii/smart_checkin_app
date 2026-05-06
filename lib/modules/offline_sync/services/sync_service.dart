// lib/modules/offline_sync/services/sync_service.dart
//
// Core offline-sync engine.
// ──────────────────────────────────────────────────────────────
// HOW IT WORKS:
//   Every offline write calls SyncService.enqueue().
//   When connectivity is detected, syncAll() drains the queue:
//     success  → remove from queue
//     failure  → increment retryCount (max 5, then mark 'failed')
//
// NOTE: Firebase calls are stubbed as _uploadToFirebase().
//       Replace the stub body with real Firestore writes.

import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../shared/constants/app_constants.dart';

// ─── Sync status for a single queue item ─────────────────────
enum SyncItemStatus { pending, inProgress, synced, failed }

// ─── Result of one sync attempt ──────────────────────────────
class SyncResult {
  final int attempted;
  final int succeeded;
  final int failed;
  final List<String> errors;

  const SyncResult({
    required this.attempted,
    required this.succeeded,
    required this.failed,
    required this.errors,
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get allSucceeded => attempted > 0 && failed == 0;
}

// ─── Service ──────────────────────────────────────────────────
class SyncService {
  static const int _maxRetries   = 5;
  static const int _batchSize    = 20; // items per sync pass
  static const _uuid = Uuid();

  Box get _queue => Hive.box(AppConstants.syncQueueBox);

  // ── Connectivity ──────────────────────────────────────────
  Future<bool> isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result.any((r) =>
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.wifi   ||
        r == ConnectivityResult.ethernet);
  }

  Stream<bool> get connectivityStream =>
      Connectivity().onConnectivityChanged.map((results) =>
          results.any((r) =>
              r == ConnectivityResult.mobile ||
              r == ConnectivityResult.wifi   ||
              r == ConnectivityResult.ethernet));

  // ── Enqueue an operation ──────────────────────────────────
  Future<String> enqueue({
    required String entityType, // 'event' | 'participant' | 'checkinLog'
    required String entityId,
    required String action,     // 'create' | 'update' | 'delete'
    required Map<String, dynamic> payload,
  }) async {
    final id = _uuid.v4();
    final item = {
      'id':           id,
      'entityType':   entityType,
      'entityId':     entityId,
      'action':       action,
      'payload':      jsonEncode(payload),
      'status':       SyncItemStatus.pending.name,
      'retryCount':   0,
      'createdAt':    DateTime.now().toIso8601String(),
      'lastAttemptAt': null,
      'errorMessage': null,
    };
    await _queue.put(id, item);
    return id;
  }

  // ── Queue accessors ───────────────────────────────────────
  List<Map<String, dynamic>> getPending() {
    return _queue.values
        .cast<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .where((m) =>
            m['status'] == SyncItemStatus.pending.name &&
            ((m['retryCount'] as int? ?? 0) < _maxRetries))
        .toList()
      ..sort((a, b) {
        final ta = DateTime.tryParse(a['createdAt'] as String? ?? '') ?? DateTime(0);
        final tb = DateTime.tryParse(b['createdAt'] as String? ?? '') ?? DateTime(0);
        return ta.compareTo(tb); // FIFO
      });
  }

  List<Map<String, dynamic>> getFailed() => _queue.values
      .cast<Map>()
      .map((m) => Map<String, dynamic>.from(m))
      .where((m) => m['status'] == SyncItemStatus.failed.name)
      .toList();

  int get pendingCount => getPending().length;
  int get failedCount  => getFailed().length;
  int get totalQueued  => _queue.length;

  // ── Sync all pending items ────────────────────────────────
  Future<SyncResult> syncAll() async {
    if (!await isOnline()) {
      return const SyncResult(
          attempted: 0, succeeded: 0, failed: 0,
          errors: ['No internet connection']);
    }

    final pending = getPending().take(_batchSize).toList();
    if (pending.isEmpty) {
      return const SyncResult(attempted: 0, succeeded: 0, failed: 0, errors: []);
    }

    int succeeded = 0;
    int failed    = 0;
    final errors  = <String>[];

    for (final item in pending) {
      await _markInProgress(item['id'] as String);
      try {
        await _uploadToFirebase(item);
        await _markSynced(item['id'] as String);
        succeeded++;
      } catch (e) {
        failed++;
        errors.add('${item['entityType']}/${item['entityId']}: $e');
        await _markFailed(item['id'] as String, e.toString());
      }
    }

    return SyncResult(
        attempted: pending.length,
        succeeded: succeeded,
        failed: failed,
        errors: errors);
  }

  // ── Retry all failed items ────────────────────────────────
  Future<void> retryFailed() async {
    final failed = getFailed();
    for (final item in failed) {
      final updated = Map<String, dynamic>.from(item)
        ..['status']     = SyncItemStatus.pending.name
        ..['retryCount'] = 0
        ..['errorMessage'] = null;
      await _queue.put(updated['id'], updated);
    }
  }

  // ── Clear synced items ────────────────────────────────────
  Future<void> clearSynced() async {
    final synced = _queue.values
        .cast<Map>()
        .where((m) => m['status'] == SyncItemStatus.synced.name)
        .map((m) => m['id'] as String)
        .toList();
    for (final id in synced) { await _queue.delete(id); }
  }

  Future<void> clearAll() => _queue.clear();

  // ── Status mutation helpers ───────────────────────────────
  Future<void> _markInProgress(String id) async {
    final item = _queue.get(id) as Map?;
    if (item == null) return;
    final updated = Map<String, dynamic>.from(item)
      ..['status']        = SyncItemStatus.inProgress.name
      ..['lastAttemptAt'] = DateTime.now().toIso8601String();
    await _queue.put(id, updated);
  }

  Future<void> _markSynced(String id) async {
    final item = _queue.get(id) as Map?;
    if (item == null) return;
    final updated = Map<String, dynamic>.from(item)
      ..['status']        = SyncItemStatus.synced.name
      ..['lastAttemptAt'] = DateTime.now().toIso8601String();
    await _queue.put(id, updated);
  }

  Future<void> _markFailed(String id, String error) async {
    final item = _queue.get(id) as Map?;
    if (item == null) return;
    final retries = (item['retryCount'] as int? ?? 0) + 1;
    final updated = Map<String, dynamic>.from(item)
      ..['retryCount']    = retries
      ..['errorMessage']  = error
      ..['lastAttemptAt'] = DateTime.now().toIso8601String()
      ..['status']        = retries >= _maxRetries
          ? SyncItemStatus.failed.name
          : SyncItemStatus.pending.name;
    await _queue.put(id, updated);
  }

  // ── Firebase upload stub ──────────────────────────────────
  // Replace this with real Firestore calls, e.g.:
  //   FirebaseFirestore.instance
  //       .collection(item['entityType'])
  //       .doc(item['entityId'])
  //       .set(jsonDecode(item['payload']));
  Future<void> _uploadToFirebase(Map<String, dynamic> item) async {
    // Simulate network latency in dev
    await Future.delayed(const Duration(milliseconds: 120));
    // TODO: replace with real Firebase write
    // throw Exception('Firebase not configured'); // uncomment to test retry
  }
}
