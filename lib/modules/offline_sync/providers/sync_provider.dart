// lib/modules/offline_sync/providers/sync_provider.dart
//
// PURPOSE: Riverpod state layer for the offline sync module.
// Exposes sync state (pending count, last sync, in-progress flag)
// and the syncNow() action to UI screens (primarily SettingsScreen).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/sync_service.dart';

// ── SyncService provider ─────────────────────────────────────────
final syncServiceProvider = Provider<SyncService>((ref) => SyncService());

// ── Sync state ───────────────────────────────────────────────────
class SyncState {
  final bool isSyncing;
  final int pendingCount;
  final String? lastSyncMessage;
  final DateTime? lastSyncTime;

  const SyncState({
    this.isSyncing = false,
    this.pendingCount = 0,
    this.lastSyncMessage,
    this.lastSyncTime,
  });

  SyncState copyWith({
    bool? isSyncing,
    int? pendingCount,
    String? lastSyncMessage,
    DateTime? lastSyncTime,
  }) =>
      SyncState(
        isSyncing: isSyncing ?? this.isSyncing,
        pendingCount: pendingCount ?? this.pendingCount,
        lastSyncMessage: lastSyncMessage ?? this.lastSyncMessage,
        lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      );
}

// ── SyncNotifier ─────────────────────────────────────────────────
class SyncNotifier extends StateNotifier<SyncState> {
  final SyncService _service;

  SyncNotifier(this._service) : super(const SyncState()) {
    _refreshPendingCount();
  }

  void _refreshPendingCount() {
    state = state.copyWith(pendingCount: _service.getPending().length);
  }

  Future<void> syncNow() async {
    if (state.isSyncing) return;
    state = state.copyWith(isSyncing: true);
    final result = await _service.syncAll();
    state = state.copyWith(
      isSyncing: false,
      pendingCount: _service.getPending().length,
      lastSyncMessage: result.message,
      lastSyncTime: DateTime.now(),
    );
  }
}

final syncProvider = StateNotifierProvider<SyncNotifier, SyncState>((ref) {
  return SyncNotifier(ref.watch(syncServiceProvider));
});

// ── Quick access: is there anything to sync? ─────────────────────
final hasPendingSyncProvider = Provider<bool>((ref) {
  return ref.watch(syncProvider).pendingCount > 0;
});
