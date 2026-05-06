// lib/features/logs/providers/logs_provider.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../shared/constants/app_constants.dart';

// ─── Filter options ───────────────────────────────────────────
enum LogFilter { all, qrOnly, manualOnly, duplicates, successful }

extension LogFilterX on LogFilter {
  String get label => switch (this) {
    LogFilter.all        => 'All',
    LogFilter.qrOnly     => 'QR',
    LogFilter.manualOnly => 'Manual',
    LogFilter.duplicates => 'Duplicates',
    LogFilter.successful => 'Success',
  };
}

// ─── Log entry view model ─────────────────────────────────────
class LogEntry {
  final String id;
  final String participantName;
  final String studentId;
  final String eventId;
  final String eventName;
  final String method;
  final DateTime timestamp;
  final bool isDuplicate;
  final bool isSuccess;
  final bool isSynced;

  const LogEntry({
    required this.id,
    required this.participantName,
    required this.studentId,
    required this.eventId,
    required this.eventName,
    required this.method,
    required this.timestamp,
    required this.isDuplicate,
    required this.isSuccess,
    required this.isSynced,
  });

  bool matchesQuery(String q) {
    if (q.isEmpty) return true;
    final lower = q.toLowerCase();
    return participantName.toLowerCase().contains(lower) ||
        studentId.toLowerCase().contains(lower) ||
        eventName.toLowerCase().contains(lower);
  }
}

// ─── Logs State ───────────────────────────────────────────────
class LogsState {
  final List<LogEntry> all;
  final List<LogEntry> filtered;
  final String query;
  final LogFilter filter;
  final bool isLoading;

  const LogsState({
    this.all      = const [],
    this.filtered = const [],
    this.query    = '',
    this.filter   = LogFilter.all,
    this.isLoading = true,
  });

  int get totalCount     => filtered.length;
  int get successCount   => filtered.where((l) => l.isSuccess).length;
  int get duplicateCount => filtered.where((l) => l.isDuplicate).length;

  LogsState copyWith({
    List<LogEntry>? all,
    List<LogEntry>? filtered,
    String? query,
    LogFilter? filter,
    bool? isLoading,
  }) => LogsState(
    all:       all       ?? this.all,
    filtered:  filtered  ?? this.filtered,
    query:     query     ?? this.query,
    filter:    filter    ?? this.filter,
    isLoading: isLoading ?? this.isLoading,
  );
}

// ─── Notifier ─────────────────────────────────────────────────
class LogsNotifier extends StateNotifier<LogsState> {
  final String? eventId; // null = show all events
  StreamSubscription? _sub;

  LogsNotifier(this.eventId) : super(const LogsState()) {
    _init();
  }

  Box get _logs        => Hive.box(AppConstants.checkinsBox);
  Box get _events      => Hive.box(AppConstants.eventsBox);

  // Build a quick eventId→name lookup
  Map<String, String> get _eventNames {
    return { for (final m in _events.values.cast<Map>())
      (m['id'] as String? ?? ''): (m['eventName'] as String? ?? 'Unknown Event') };
  }

  void _init() {
    _load();
    _sub = _logs.watch().listen((_) => _load());
  }

  void _load() {
    final names = _eventNames;
    var raw = _logs.values.cast<Map>().toList();

    // Scope to event if provided
    if (eventId != null) {
      raw = raw.where((l) => l['eventId'] == eventId).toList();
    }

    // Sort newest first
    raw.sort((a, b) {
      final ta = DateTime.tryParse(a['timestamp'] as String? ?? '') ?? DateTime(0);
      final tb = DateTime.tryParse(b['timestamp'] as String? ?? '') ?? DateTime(0);
      return tb.compareTo(ta);
    });

    final entries = raw.map((l) {
      final eId = l['eventId'] as String? ?? '';
      return LogEntry(
        id:              l['id']              as String? ?? '',
        participantName: l['participantName'] as String? ?? 'Unknown',
        studentId:       l['studentId']       as String? ?? '—',
        eventId:         eId,
        eventName:       names[eId] ?? 'Unknown Event',
        method:          l['method']          as String? ?? 'manual',
        timestamp: DateTime.tryParse(l['timestamp'] as String? ?? '') ?? DateTime.now(),
        isDuplicate: (l['status'] as String?) == 'duplicate',
        isSuccess:   (l['status'] as String?) == 'success',
        isSynced:    l['isSynced'] as bool? ?? false,
      );
    }).toList();

    state = state.copyWith(all: entries, isLoading: false);
    _applyFilters();
  }

  void _applyFilters() {
    var result = state.all;

    // Text search
    if (state.query.isNotEmpty) {
      result = result.where((l) => l.matchesQuery(state.query)).toList();
    }

    // Filter chip
    result = switch (state.filter) {
      LogFilter.qrOnly     => result.where((l) => l.method == 'qr').toList(),
      LogFilter.manualOnly => result.where((l) => l.method == 'manual').toList(),
      LogFilter.duplicates => result.where((l) => l.isDuplicate).toList(),
      LogFilter.successful => result.where((l) => l.isSuccess).toList(),
      LogFilter.all        => result,
    };

    state = state.copyWith(filtered: result);
  }

  void setQuery(String q) {
    state = state.copyWith(query: q);
    _applyFilters();
  }

  void setFilter(LogFilter f) {
    state = state.copyWith(filter: f);
    _applyFilters();
  }

  void clearSearch() {
    state = state.copyWith(query: '');
    _applyFilters();
  }

  void refresh() => _load();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ─── Providers ────────────────────────────────────────────────
// Scoped to one event
final logsProvider = StateNotifierProvider.autoDispose
    .family<LogsNotifier, LogsState, String>(
  (ref, eventId) => LogsNotifier(eventId),
);

// Global — all events
final allLogsProvider = StateNotifierProvider.autoDispose<LogsNotifier, LogsState>(
  (ref) => LogsNotifier(null),
);
