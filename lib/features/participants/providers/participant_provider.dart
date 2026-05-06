// lib/features/participants/providers/participant_provider.dart
//
// Participant Management — StateNotifierProvider
// CRUD + search + QR payload generation

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../shared/constants/app_constants.dart';

// ─── View model ───────────────────────────────────────────────
class ParticipantEntry {
  final String id, name, studentId, email, phone, department, qrCode, eventId;
  final bool isCheckedIn;
  final DateTime? checkInTime;
  final String? checkInMethod;
  final DateTime registeredAt;

  const ParticipantEntry({
    required this.id, required this.name, required this.studentId,
    required this.email, required this.phone, required this.department,
    required this.qrCode, required this.eventId,
    this.isCheckedIn = false, this.checkInTime, this.checkInMethod,
    required this.registeredAt,
  });

  factory ParticipantEntry.fromMap(Map<String, dynamic> m) => ParticipantEntry(
    id:            m['id']          as String,
    name:          m['name']        as String? ?? '',
    studentId:     m['studentId']   as String? ?? '',
    email:         m['email']       as String? ?? '',
    phone:         m['phone']       as String? ?? '',
    department:    m['department']  as String? ?? '',
    qrCode:        m['qrCode']      as String? ?? '',
    eventId:       m['eventId']     as String? ?? '',
    isCheckedIn:   m['isCheckedIn'] as bool?   ?? false,
    checkInTime:   m['checkInTime'] != null
        ? DateTime.tryParse(m['checkInTime'] as String) : null,
    checkInMethod: m['checkInMethod'] as String?,
    registeredAt:  DateTime.tryParse(m['registeredAt'] as String? ?? '')
        ?? DateTime.now(),
  );

  bool matchesQuery(String q) {
    if (q.isEmpty) return true;
    final l = q.toLowerCase();
    return name.toLowerCase().contains(l) ||
        studentId.toLowerCase().contains(l) ||
        email.toLowerCase().contains(l);
  }
}

// ─── State ────────────────────────────────────────────────────
class ParticipantState {
  final AsyncValue<List<ParticipantEntry>> participants;
  final String searchQuery;
  final bool showCheckedInOnly;

  const ParticipantState({
    this.participants    = const AsyncLoading(),
    this.searchQuery     = '',
    this.showCheckedInOnly = false,
  });

  List<ParticipantEntry> get filtered {
    final list = participants.valueOrNull ?? [];
    return list.where((p) {
      final matchesSearch  = p.matchesQuery(searchQuery);
      final matchesFilter  = !showCheckedInOnly || p.isCheckedIn;
      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get checkedInCount => (participants.valueOrNull ?? [])
      .where((p) => p.isCheckedIn).length;

  ParticipantState copyWith({
    AsyncValue<List<ParticipantEntry>>? participants,
    String? searchQuery,
    bool? showCheckedInOnly,
  }) => ParticipantState(
    participants:      participants      ?? this.participants,
    searchQuery:       searchQuery       ?? this.searchQuery,
    showCheckedInOnly: showCheckedInOnly ?? this.showCheckedInOnly,
  );
}

// ─── Notifier ─────────────────────────────────────────────────
class ParticipantNotifier extends StateNotifier<ParticipantState> {
  final String eventId;
  final _uuid = const Uuid();

  ParticipantNotifier(this.eventId) : super(const ParticipantState()) {
    load();
  }

  Box get _box => Hive.box(AppConstants.participantsBox);

  Future<void> load() async {
    state = state.copyWith(participants: const AsyncLoading());
    try {
      final entries = _box.values
          .cast<Map>()
          .where((m) => m['eventId'] == eventId)
          .map((m) => ParticipantEntry.fromMap(Map<String, dynamic>.from(m)))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      state = state.copyWith(participants: AsyncData(entries));
    } catch (e, st) {
      state = state.copyWith(participants: AsyncError(e, st));
    }
  }

  // ── Add participant ───────────────────────────────────────
  Future<void> add({
    required String name, required String studentId,
    required String email, String phone = '', String department = '',
  }) async {
    final id     = _uuid.v4();
    final qrCode = 'CHECKIN:$eventId:$id';
    final entry  = {
      'id': id, 'name': name, 'studentId': studentId,
      'email': email, 'phone': phone, 'department': department,
      'qrCode': qrCode, 'eventId': eventId,
      'isCheckedIn': false, 'checkInTime': null, 'checkInMethod': null,
      'registeredAt': DateTime.now().toIso8601String(), 'isSynced': false,
    };
    await _box.put(id, entry);
    await load();
  }

  // ── Delete participant ────────────────────────────────────
  Future<void> delete(String id) async {
    await _box.delete(id);
    await load();
  }

  // ── Search ────────────────────────────────────────────────
  void setQuery(String q) => state = state.copyWith(searchQuery: q);

  void toggleCheckedInFilter() => state = state.copyWith(
    showCheckedInOnly: !state.showCheckedInOnly,
  );

  void clearFilters() => state = state.copyWith(
    searchQuery: '', showCheckedInOnly: false,
  );
}

// ─── Provider ─────────────────────────────────────────────────
final participantProvider = StateNotifierProvider.autoDispose
    .family<ParticipantNotifier, ParticipantState, String>(
  (ref, eventId) => ParticipantNotifier(eventId),
);
