// lib/features/events/providers/event_setup_provider.dart
//
// Provider: EventSetupNotifier
// Manages all form state for the Event Setup Screen.
// Keeps date/time separate from TextEditingControllers so
// Riverpod owns the truth and controllers stay in sync.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../models/event_model.dart';
import '../../../core/constants/app_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';

// ─────────────────────────────────────────────────────────────
// Form State
// ─────────────────────────────────────────────────────────────
class EventSetupState {
  final bool isLoading;
  final bool isSaved;
  final String? errorMessage;

  // Form values (owned by Riverpod)
  final String eventName;
  final DateTime? eventDate;
  final TimeOfDay? eventTime;
  final int? maxCapacity;

  const EventSetupState({
    this.isLoading    = false,
    this.isSaved      = false,
    this.errorMessage,
    this.eventName    = '',
    this.eventDate,
    this.eventTime,
    this.maxCapacity,
  });

  // ── Computed helpers ──────────────────────────────────────
  bool get hasDate     => eventDate != null;
  bool get hasTime     => eventTime != null;
  bool get hasCapacity => maxCapacity != null && maxCapacity! > 0;

  /// Combined DateTime for Hive storage
  DateTime? get combinedDateTime {
    if (eventDate == null) return null;
    final t = eventTime ?? const TimeOfDay(hour: 9, minute: 0);
    return DateTime(
      eventDate!.year, eventDate!.month, eventDate!.day,
      t.hour, t.minute,
    );
  }

  String get formattedDate => eventDate == null
      ? 'Select date'
      : '${eventDate!.day.toString().padLeft(2, '0')} / '
        '${eventDate!.month.toString().padLeft(2, '0')} / '
        '${eventDate!.year}';

  String get formattedTime {
    if (eventTime == null) return 'Select time';
    final h = eventTime!.hour.toString().padLeft(2, '0');
    final m = eventTime!.minute.toString().padLeft(2, '0');
    final period = eventTime!.period == DayPeriod.am ? 'AM' : 'PM';
    final h12 = eventTime!.hourOfPeriod.toString().padLeft(2, '0');
    return '$h12:$m $period';
  }

  // ── copyWith ──────────────────────────────────────────────
  EventSetupState copyWith({
    bool? isLoading,
    bool? isSaved,
    String? errorMessage,
    String? eventName,
    DateTime? eventDate,
    TimeOfDay? eventTime,
    int? maxCapacity,
    bool clearError = false,
    bool clearDate  = false,
    bool clearTime  = false,
  }) =>
      EventSetupState(
        isLoading:    isLoading    ?? this.isLoading,
        isSaved:      isSaved      ?? this.isSaved,
        errorMessage: clearError   ? null : errorMessage ?? this.errorMessage,
        eventName:    eventName    ?? this.eventName,
        eventDate:    clearDate    ? null : eventDate    ?? this.eventDate,
        eventTime:    clearTime    ? null : eventTime    ?? this.eventTime,
        maxCapacity:  maxCapacity  ?? this.maxCapacity,
      );
}

// ─────────────────────────────────────────────────────────────
// Notifier
// ─────────────────────────────────────────────────────────────
class EventSetupNotifier extends StateNotifier<EventSetupState> {
  EventSetupNotifier() : super(const EventSetupState());

  final _uuid = const Uuid();

  // ── Field updaters (called from screen) ──────────────────
  void setEventName(String value) =>
      state = state.copyWith(eventName: value, clearError: true);

  void setDate(DateTime date) =>
      state = state.copyWith(eventDate: date, clearError: true);

  void setTime(TimeOfDay time) =>
      state = state.copyWith(eventTime: time, clearError: true);

  void setCapacity(String raw) {
    final n = int.tryParse(raw.trim());
    state = state.copyWith(maxCapacity: n, clearError: true);
  }

  void resetForm() => state = const EventSetupState();

  // ── Validation ────────────────────────────────────────────
  String? validate() {
    if (state.eventName.trim().isEmpty) return 'Event name is required.';
    if (state.eventName.trim().length < 3)
      return 'Event name must be at least 3 characters.';
    if (!state.hasDate) return 'Please select an event date.';
    if (state.eventDate!.isBefore(
      DateTime.now().subtract(const Duration(days: 1)),
    )) return 'Event date cannot be in the past.';
    if (!state.hasCapacity) return 'Please enter a valid maximum capacity.';
    if (state.maxCapacity! < 1) return 'Capacity must be at least 1.';
    if (state.maxCapacity! > 100000) return 'Capacity is unrealistically large.';
    return null; // valid
  }

  // ── Save to Hive ──────────────────────────────────────────
  Future<bool> saveEvent() async {
    // 1. Validate
    final error = validate();
    if (error != null) {
      state = state.copyWith(errorMessage: error);
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final box = Hive.box(AppConstants.eventsBox);
      final now = DateTime.now();

      final event = EventModel(
        id:             _uuid.v4(),
        eventName:      state.eventName.trim(),
        eventDate:      state.combinedDateTime!,
        maxCapacity:    state.maxCapacity!,
        checkedInCount: 0,
        status:         'upcoming',
        createdAt:      now,
        updatedAt:      now,
        isSynced:       false,
      );

      await box.put(event.id, event.toMap());

      state = state.copyWith(isLoading: false, isSaved: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to save event. Please try again.',
      );
      return false;
    }
  }
}

// ─────────────────────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────────────────────
final eventSetupProvider =
    StateNotifierProvider.autoDispose<EventSetupNotifier, EventSetupState>(
  (ref) => EventSetupNotifier(),
);
