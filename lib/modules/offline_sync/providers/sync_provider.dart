// lib/modules/offline_sync/providers/sync_provider.dart
//
// Riverpod state layer for offline sync.
// SyncNotifier:
//   - Listens to connectivity changes
//   - Auto-syncs when connection is restored
//   - Exposes SyncState for the Settings/Sync screen

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/sync_service.dart';

// ─── State ────────────────────────────────────────────────────
class SyncState {
  final bool     isOnline;
  final bool     isSyncing;
  final int      pendingCount;
  final int      failedCount;
  final DateTime? lastSyncAt;
  final String?  lastSyncMessage;
  final bool     hasError;

  const SyncState({
    this.isOnline        = false,
    this.isSyncing       = false,
    this.pendingCount    = 0,
    this.failedCount     = 0,
    this.lastSyncAt,
    this.lastSyncMessage,
    this.hasError        = false,
  });

  bool get needsSync  => pendingCount > 0;
  bool get isHealthy  => !hasError && failedCount == 0;

  SyncState copyWith({
    bool?     isOnline,
    bool?     isSyncing,
    int?      pendingCount,
    int?      failedCount,
    DateTime? lastSyncAt,
    String?   lastSyncMessage,
    bool?     hasError,
  }) => SyncState(
    isOnline:        isOnline        ?? this.isOnline,
    isSyncing:       isSyncing       ?? this.isSyncing,
    pendingCount:    pendingCount    ?? this.pendingCount,
    failedCount:     failedCount     ?? this.failedCount,
    lastSyncAt:      lastSyncAt      ?? this.lastSyncAt,
    lastSyncMessage: lastSyncMessage ?? this.lastSyncMessage,
    hasError:        hasError        ?? this.hasError,
  );
}

// ─── Notifier ─────────────────────────────────────────────────
class SyncNotifier extends StateNotifier<SyncState> {
  final SyncService _svc;
  StreamSubscription<bool>? _connectSub;
  Timer? _autoSyncTimer;

  SyncNotifier(this._svc) : super(const SyncState()) {
    _init();
  }

  // ── Bootstrap ─────────────────────────────────────────────
  Future<void> _init() async {
    // Initial connectivity check
    final online = await _svc.isOnline();
    state = state.copyWith(
      isOnline:     online,
      pendingCount: _svc.pendingCount,
      failedCount:  _svc.failedCount,
    );

    // Listen for connectivity changes
    _connectSub = _svc.connectivityStream.listen((online) async {
      state = state.copyWith(isOnline: online);
      if (online && state.needsSync) {
        // Small delay to let network stabilise
        await Future.delayed(const Duration(seconds: 2));
        await syncNow();
      }
    });

    // Periodic sync every 5 minutes when online
    _autoSyncTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) async {
        if (state.isOnline && state.needsSync && !state.isSyncing) {
          await syncNow();
        }
      },
    );

    // Initial sync if online and has pending
    if (online && state.needsSync) {
      await Future.delayed(const Duration(seconds: 1));
      await syncNow();
    }
  }

  // ── Manual / triggered sync ───────────────────────────────
  Future<void> syncNow() async {
    if (state.isSyncing) return; // guard against parallel calls

    state = state.copyWith(isSyncing: true, hasError: false);

    final result = await _svc.syncAll();

    // Clean up synced items from queue
    await _svc.clearSynced();

    final msg = result.attempted == 0
        ? 'Nothing to sync'
        : result.allSucceeded
            ? '✅ Synced ${result.succeeded} item(s) successfully'
            : '⚠️ ${result.succeeded} synced, ${result.failed} failed';

    state = state.copyWith(
      isSyncing:       false,
      pendingCount:    _svc.pendingCount,
      failedCount:     _svc.failedCount,
      lastSyncAt:      DateTime.now(),
      lastSyncMessage: msg,
      hasError:        result.hasErrors,
    );
  }

  // ── Retry all failed ──────────────────────────────────────
  Future<void> retryFailed() async {
    await _svc.retryFailed();
    state = state.copyWith(
      pendingCount: _svc.pendingCount,
      failedCount:  _svc.failedCount,
    );
    if (state.isOnline) await syncNow();
  }

  // ── Refresh counts ────────────────────────────────────────
  void refreshCounts() {
    state = state.copyWith(
      pendingCount: _svc.pendingCount,
      failedCount:  _svc.failedCount,
    );
  }

  // ── Clear queue ───────────────────────────────────────────
  Future<void> clearAll() async {
    await _svc.clearAll();
    state = state.copyWith(pendingCount: 0, failedCount: 0);
  }

  @override
  void dispose() {
    _connectSub?.cancel();
    _autoSyncTimer?.cancel();
    super.dispose();
  }
}

// ─── Providers ────────────────────────────────────────────────
final syncServiceProvider = Provider<SyncService>((ref) => SyncService());

final syncProvider =
    StateNotifierProvider<SyncNotifier, SyncState>((ref) {
  return SyncNotifier(ref.watch(syncServiceProvider));
});

// Convenience: is there anything pending?
final hasPendingSyncProvider = Provider<bool>((ref) {
  return ref.watch(syncProvider).pendingCount > 0;
});

// Convenience: connectivity-only watch
final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(syncProvider).isOnline;
});
