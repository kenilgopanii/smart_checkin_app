// lib/features/checkin/providers/checkin_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../shared/constants/app_constants.dart';

// ─── Outcome types ────────────────────────────────────────────
enum CheckinOutcome { idle, loading, success, duplicate, notFound, capacityFull, eventInactive }

class CheckinResult {
  final CheckinOutcome outcome;
  final String message;
  final String? participantName;
  final String? studentId;
  final String? method;

  const CheckinResult({
    required this.outcome,
    required this.message,
    this.participantName,
    this.studentId,
    this.method,
  });

  static const idle    = CheckinResult(outcome: CheckinOutcome.idle,    message: '');
  static const loading = CheckinResult(outcome: CheckinOutcome.loading, message: 'Processing...');

  bool get isSuccess   => outcome == CheckinOutcome.success;
  bool get isError     => outcome == CheckinOutcome.notFound ||
                          outcome == CheckinOutcome.capacityFull ||
                          outcome == CheckinOutcome.eventInactive;
  bool get isDuplicate => outcome == CheckinOutcome.duplicate;
  bool get isActive    => outcome != CheckinOutcome.idle;
}

// ─── State ───────────────────────────────────────────────────
class CheckinState {
  final CheckinResult result;
  final bool scannerActive;
  final int totalCheckins;
  final int maxCapacity;

  const CheckinState({
    this.result       = CheckinResult.idle,
    this.scannerActive = true,
    this.totalCheckins = 0,
    this.maxCapacity   = 0,
  });

  double get occupancy => maxCapacity > 0 ? totalCheckins / maxCapacity : 0;
  bool   get isFull    => totalCheckins >= maxCapacity && maxCapacity > 0;

  CheckinState copyWith({
    CheckinResult? result,
    bool? scannerActive,
    int? totalCheckins,
    int? maxCapacity,
  }) => CheckinState(
    result:        result        ?? this.result,
    scannerActive: scannerActive ?? this.scannerActive,
    totalCheckins: totalCheckins ?? this.totalCheckins,
    maxCapacity:   maxCapacity   ?? this.maxCapacity,
  );
}

// ─── Notifier ─────────────────────────────────────────────────
class CheckinNotifier extends StateNotifier<CheckinState> {
  final String eventId;
  final _uuid = const Uuid();
  DateTime? _lastScan;

  CheckinNotifier(this.eventId) : super(const CheckinState()) {
    _loadEventStats();
  }

  Box get _events      => Hive.box(AppConstants.eventsBox);
  Box get _participants => Hive.box(AppConstants.participantsBox);
  Box get _logs        => Hive.box(AppConstants.checkinsBox);

  // ── Load event stats ──────────────────────────────────────
  void _loadEventStats() {
    final raw = _events.values.cast<Map>().where((m) => m['id'] == eventId).toList();
    if (raw.isEmpty) return;
    final e = raw.first;
    state = state.copyWith(
      totalCheckins: (e['checkedInCount'] as int?) ?? 0,
      maxCapacity:   (e['maxCapacity']    as int?) ?? 0,
    );
  }

  // ── Cooldown guard ────────────────────────────────────────
  bool _canScan() {
    final now = DateTime.now();
    if (_lastScan != null &&
        now.difference(_lastScan!).inMilliseconds < AppConstants.qrScanCooldownMs) {
      return false;
    }
    _lastScan = now;
    return true;
  }

  // ── QR check-in ───────────────────────────────────────────
  Future<void> processQr(String rawValue) async {
    if (!_canScan() || state.result.outcome == CheckinOutcome.loading) return;
    state = state.copyWith(result: CheckinResult.loading, scannerActive: false);
    await Future.delayed(const Duration(milliseconds: 300));
    await _process(qrCode: rawValue, method: 'qr');
  }

  // ── Manual check-in ───────────────────────────────────────
  Future<void> processManual(String studentId) async {
    if (studentId.trim().isEmpty) {
      state = state.copyWith(
        result: const CheckinResult(
          outcome: CheckinOutcome.notFound,
          message: 'Please enter a participant ID.',
        ),
      );
      return;
    }
    state = state.copyWith(result: CheckinResult.loading);
    await Future.delayed(const Duration(milliseconds: 300));
    await _process(studentId: studentId.trim(), method: 'manual');
  }

  // ── Core validation logic ─────────────────────────────────
  Future<void> _process({String? qrCode, String? studentId, required String method}) async {
    // 1. Event exists & active?
    final eventMaps = _events.values.cast<Map>().where((m) => m['id'] == eventId).toList();
    if (eventMaps.isEmpty) {
      return _setResult(CheckinResult(outcome: CheckinOutcome.eventInactive, message: 'Event not found.'));
    }
    final event = Map<String, dynamic>.from(eventMaps.first);
    if ((event['status'] as String?) != 'active') {
      return _setResult(CheckinResult(outcome: CheckinOutcome.eventInactive,
          message: 'Event is not active. Please activate it first.'));
    }

    // 2. Capacity check
    final count = (event['checkedInCount'] as int?) ?? 0;
    final max   = (event['maxCapacity']    as int?) ?? 0;
    if (max > 0 && count >= max) {
      return _setResult(CheckinResult(outcome: CheckinOutcome.capacityFull,
          message: 'Event is at full capacity ($max/$max).'));
    }

    // 3. Find participant
    final allParticipants = _participants.values.cast<Map>().toList();
    Map<String, dynamic>? participant;

    if (qrCode != null) {
      final matches = allParticipants.where((p) =>
          p['qrCode'] == qrCode && p['eventId'] == eventId).toList();
      if (matches.isNotEmpty) participant = Map<String, dynamic>.from(matches.first);
    } else if (studentId != null) {
      final matches = allParticipants.where((p) =>
          p['studentId']?.toString().toLowerCase() == studentId.toLowerCase() &&
          p['eventId'] == eventId).toList();
      if (matches.isNotEmpty) participant = Map<String, dynamic>.from(matches.first);
    }

    if (participant == null) {
      return _setResult(CheckinResult(
          outcome: CheckinOutcome.notFound,
          message: qrCode != null
              ? 'QR code not registered for this event.'
              : 'ID "$studentId" not found for this event.'));
    }

    // 4. Duplicate check
    final name = (participant['name'] as String?) ?? 'Unknown';
    final pid  = participant['id'] as String;
    final sid  = (participant['studentId'] as String?) ?? '';

    if ((participant['isCheckedIn'] as bool?) == true) {
      await _addLog(pid, name, sid, method, isDuplicate: true);
      return _setResult(CheckinResult(
          outcome: CheckinOutcome.duplicate,
          message: '$name is already checked in.',
          participantName: name,
          studentId: sid,
          method: method));
    }

    // 5. Mark checked in
    participant['isCheckedIn']   = true;
    participant['checkInTime']   = DateTime.now().toIso8601String();
    participant['checkInMethod'] = method;
    await _participants.put(participant['id'], participant);

    // 6. Increment count
    event['checkedInCount'] = count + 1;
    await _events.put(event['id'], event);

    // 7. Add log
    await _addLog(pid, name, sid, method, isDuplicate: false);

    state = state.copyWith(totalCheckins: count + 1);
    _setResult(CheckinResult(
        outcome: CheckinOutcome.success,
        message: 'Welcome, $name! 🎉',
        participantName: name,
        studentId: sid,
        method: method));
  }

  Future<void> _addLog(String participantId, String name,
      String studentId, String method, {required bool isDuplicate}) async {
    final log = {
      'id':              _uuid.v4(),
      'participantId':   participantId,
      'eventId':         eventId,
      'timestamp':       DateTime.now().toIso8601String(),
      'status':          isDuplicate ? 'duplicate' : 'success',
      'participantName': name,
      'studentId':       studentId,
      'method':          method,
      'isSynced':        false,
    };
    await _logs.put(log['id'], log);
  }

  void _setResult(CheckinResult r) {
    state = state.copyWith(result: r, scannerActive: false);
  }

  void reset() {
    _loadEventStats();
    state = state.copyWith(result: CheckinResult.idle, scannerActive: true);
  }

  void pauseScanner()  => state = state.copyWith(scannerActive: false);
  void resumeScanner() => state = state.copyWith(scannerActive: true);
}

// ─── Provider ─────────────────────────────────────────────────
final checkinProvider = StateNotifierProvider.autoDispose
    .family<CheckinNotifier, CheckinState, String>((ref, eventId) {
  return CheckinNotifier(eventId);
});
