// lib/features/dashboard/providers/dashboard_provider.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../shared/constants/app_constants.dart';

// ─── Crowd Level ──────────────────────────────────────────────
enum CrowdLevel { safe, moderate, full }

extension CrowdLevelX on CrowdLevel {
  String get label => switch (this) {
    CrowdLevel.safe     => 'Safe',
    CrowdLevel.moderate => 'Moderate',
    CrowdLevel.full     => 'Full',
  };
  String get emoji => switch (this) {
    CrowdLevel.safe     => '🟢',
    CrowdLevel.moderate => '🟡',
    CrowdLevel.full     => '🔴',
  };
  static CrowdLevel fromOccupancy(double occ) {
    if (occ >= 0.90) return CrowdLevel.full;
    if (occ >= 0.60) return CrowdLevel.moderate;
    return CrowdLevel.safe;
  }
}

// ─── Recent log entry (denormalised for display) ──────────────
class RecentEntry {
  final String participantName;
  final String studentId;
  final String method;
  final DateTime timestamp;
  final bool isDuplicate;
  const RecentEntry({
    required this.participantName, required this.studentId,
    required this.method, required this.timestamp, required this.isDuplicate,
  });
}

// ─── Dashboard Stats ──────────────────────────────────────────
class DashboardStats {
  final String  eventId;
  final String  eventName;
  final String  status;
  final int     totalParticipants;
  final int     checkedIn;
  final int     maxCapacity;
  final int     duplicates;
  final int     qrCount;
  final int     manualCount;
  final List<RecentEntry> recentLogs;
  // Hourly buckets [0..23] = check-in count for that hour today
  final List<int> hourlyBuckets;

  const DashboardStats({
    required this.eventId,
    required this.eventName,
    required this.status,
    required this.totalParticipants,
    required this.checkedIn,
    required this.maxCapacity,
    required this.duplicates,
    required this.qrCount,
    required this.manualCount,
    required this.recentLogs,
    required this.hourlyBuckets,
  });

  static DashboardStats empty(String id) => DashboardStats(
    eventId: id, eventName: '—', status: 'unknown',
    totalParticipants: 0, checkedIn: 0, maxCapacity: 0,
    duplicates: 0, qrCount: 0, manualCount: 0,
    recentLogs: [], hourlyBuckets: List.filled(24, 0),
  );

  double get occupancy => maxCapacity > 0 ? checkedIn / maxCapacity : 0.0;
  int    get remaining => maxCapacity - checkedIn;
  CrowdLevel get crowdLevel => CrowdLevelX.fromOccupancy(occupancy);
  bool   get isFull    => checkedIn >= maxCapacity && maxCapacity > 0;

  int get peakHour {
    int max = 0; int peak = 0;
    for (int i = 0; i < 24; i++) {
      if (hourlyBuckets[i] > max) { max = hourlyBuckets[i]; peak = i; }
    }
    return peak;
  }
}

// ─── Notifier ─────────────────────────────────────────────────
class DashboardNotifier extends StateNotifier<AsyncValue<DashboardStats>> {
  final String eventId;
  StreamSubscription? _eventSub;
  StreamSubscription? _logSub;

  DashboardNotifier(this.eventId) : super(const AsyncLoading()) {
    _init();
  }

  Box get _events       => Hive.box(AppConstants.eventsBox);
  Box get _participants  => Hive.box(AppConstants.participantsBox);
  Box get _logs         => Hive.box(AppConstants.checkinsBox);

  void _init() {
    _compute();
    // Watch both boxes for live updates
    _eventSub = _events.watch().listen((_) => _compute());
    _logSub   = _logs.watch().listen((_)   => _compute());
  }

  void _compute() {
    try {
      // Event
      final eventMaps = _events.values.cast<Map>()
          .where((m) => m['id'] == eventId).toList();
      if (eventMaps.isEmpty) {
        state = AsyncData(DashboardStats.empty(eventId));
        return;
      }
      final e = eventMaps.first;

      // Participants for this event
      final parts = _participants.values.cast<Map>()
          .where((p) => p['eventId'] == eventId).toList();

      // Logs for this event
      final allLogs = _logs.values.cast<Map>()
          .where((l) => l['eventId'] == eventId).toList();

      // Sort logs newest-first
      allLogs.sort((a, b) {
        final ta = DateTime.tryParse(a['timestamp'] as String? ?? '') ?? DateTime(0);
        final tb = DateTime.tryParse(b['timestamp'] as String? ?? '') ?? DateTime(0);
        return tb.compareTo(ta);
      });

      // Hourly buckets (today only)
      final buckets = List.filled(24, 0);
      final today   = DateTime.now();
      for (final log in allLogs) {
        final ts = DateTime.tryParse(log['timestamp'] as String? ?? '');
        if (ts != null && ts.year == today.year &&
            ts.month == today.month && ts.day == today.day &&
            log['status'] == 'success') {
          buckets[ts.hour]++;
        }
      }

      // Recent entries (last 8, any status)
      final recent = allLogs.take(8).map((l) => RecentEntry(
        participantName: (l['participantName'] as String?) ?? 'Unknown',
        studentId:       (l['studentId']       as String?) ?? '—',
        method:          (l['method']          as String?) ?? 'manual',
        timestamp: DateTime.tryParse(l['timestamp'] as String? ?? '') ?? DateTime.now(),
        isDuplicate: (l['status'] as String?) == 'duplicate',
      )).toList();

      state = AsyncData(DashboardStats(
        eventId:           eventId,
        eventName:         (e['eventName'] as String?) ?? 'Event',
        status:            (e['status']    as String?) ?? 'unknown',
        totalParticipants: parts.length,
        checkedIn:         (e['checkedInCount'] as int?) ?? 0,
        maxCapacity:       (e['maxCapacity']    as int?) ?? 0,
        duplicates:        allLogs.where((l) => l['status'] == 'duplicate').length,
        qrCount:           allLogs.where((l) => l['method']  == 'qr'     && l['status'] == 'success').length,
        manualCount:       allLogs.where((l) => l['method']  == 'manual' && l['status'] == 'success').length,
        recentLogs:        recent,
        hourlyBuckets:     buckets,
      ));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  void refresh() => _compute();

  @override
  void dispose() {
    _eventSub?.cancel();
    _logSub?.cancel();
    super.dispose();
  }
}

// ─── Providers ────────────────────────────────────────────────
final dashboardProvider = StateNotifierProvider.autoDispose
    .family<DashboardNotifier, AsyncValue<DashboardStats>, String>(
  (ref, eventId) => DashboardNotifier(eventId),
);
