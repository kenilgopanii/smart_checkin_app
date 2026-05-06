import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/event_model.dart';
import '../../../shared/constants/app_constants.dart';
import './event_provider.dart';

class EventSetupState {
  final bool isLoading;
  final bool isSaved;
  final String? errorMessage;
  final String eventName;
  final String description;
  final String venue;
  final DateTime? eventDate;
  final TimeOfDay? eventTime;
  final int? maxCapacity;

  const EventSetupState({
    this.isLoading = false,
    this.isSaved = false,
    this.errorMessage,
    this.eventName = '',
    this.description = '',
    this.venue = '',
    this.eventDate,
    this.eventTime,
    this.maxCapacity,
  });

  bool get hasDate => eventDate != null;
  bool get hasTime => eventTime != null;
  bool get hasCapacity => maxCapacity != null && maxCapacity! > 0;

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
      : '${eventDate!.day.toString().padLeft(2, '0')} / ${eventDate!.month.toString().padLeft(2, '0')} / ${eventDate!.year}';

  String get formattedTime {
    if (eventTime == null) return 'Select time';
    final m = eventTime!.minute.toString().padLeft(2, '0');
    final period = eventTime!.period == DayPeriod.am ? 'AM' : 'PM';
    final h12 = eventTime!.hourOfPeriod.toString().padLeft(2, '0');
    return '$h12:$m $period';
  }

  EventSetupState copyWith({
    bool? isLoading,
    bool? isSaved,
    String? errorMessage,
    String? eventName,
    String? description,
    String? venue,
    DateTime? eventDate,
    TimeOfDay? eventTime,
    int? maxCapacity,
    bool clearError = false,
  }) =>
      EventSetupState(
        isLoading: isLoading ?? this.isLoading,
        isSaved: isSaved ?? this.isSaved,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
        eventName: eventName ?? this.eventName,
        description: description ?? this.description,
        venue: venue ?? this.venue,
        eventDate: eventDate ?? this.eventDate,
        eventTime: eventTime ?? this.eventTime,
        maxCapacity: maxCapacity ?? this.maxCapacity,
      );
}

class EventSetupNotifier extends StateNotifier<EventSetupState> {
  final Ref ref;
  EventSetupNotifier(this.ref) : super(const EventSetupState());

  void setEventName(String value) => state = state.copyWith(eventName: value, clearError: true);
  void setDescription(String value) => state = state.copyWith(description: value, clearError: true);
  void setVenue(String value) => state = state.copyWith(venue: value, clearError: true);
  void setDate(DateTime date) => state = state.copyWith(eventDate: date, clearError: true);
  void setTime(TimeOfDay time) => state = state.copyWith(eventTime: time, clearError: true);
  void setCapacity(String raw) {
    final n = int.tryParse(raw.trim());
    state = state.copyWith(maxCapacity: n, clearError: true);
  }

  void resetForm() => state = const EventSetupState();

  String? validate() {
    if (state.eventName.trim().isEmpty) return 'Event name is required.';
    if (!state.hasDate) return 'Please select an event date.';
    if (!state.hasCapacity) return 'Please enter a valid capacity.';
    return null;
  }

  Future<bool> saveEvent() async {
    final error = validate();
    if (error != null) {
      state = state.copyWith(errorMessage: error);
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final svc = ref.read(eventServiceProvider);
      
      await svc.create(
        name: state.eventName.trim(),
        description: state.description.trim(),
        venue: state.venue.trim(),
        organizerName: 'Organizer', // Default for now
        startTime: state.combinedDateTime!,
        endTime: state.combinedDateTime!.add(const Duration(hours: 4)),
        maxCapacity: state.maxCapacity!,
      );

      // Refresh the list
      ref.read(eventsProvider.notifier).load();

      state = state.copyWith(isLoading: false, isSaved: true);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to save: $e');
      return false;
    }
  }
}

final eventSetupProvider = StateNotifierProvider.autoDispose<EventSetupNotifier, EventSetupState>(
  (ref) => EventSetupNotifier(ref),
);
