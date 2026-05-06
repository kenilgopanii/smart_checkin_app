import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/event_provider.dart';
import '../../auth/providers/auth_provider.dart';

class EventsListScreen extends ConsumerWidget {
  const EventsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEvents = ref.watch(eventsProvider);
    final authState = ref.watch(authProvider);
    final isOrganizer = authState.user?.role == UserRole.organizer;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('My Events',
            style: TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w700, fontSize: 20,
                color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textPrimary),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: asyncEvents.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppColors.error,
                  fontFamily: 'Poppins')),
        ),
        data: (events) {
          if (events.isEmpty) {
            return _EmptyState(isOrganizer: isOrganizer);
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            itemCount: events.length,
            itemBuilder: (ctx, i) {
              final ev = events[i];
              return _EventCard(
                eventName: ev.name,
                date: ev.startTime,
                capacity: ev.maxCapacity,
                checkedIn: ev.checkedInCount,
                onTap: () {
                  if (isOrganizer) {
                    context.go('/event/${ev.id}/dashboard?name=${Uri.encodeComponent(ev.name)}');
                  } else {
                    context.go('/event/${ev.id}/checkin?name=${Uri.encodeComponent(ev.name)}');
                  }
                },
              );
            },
          );
        },
      ),
      floatingActionButton: isOrganizer 
        ? FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            onPressed: () => context.push('/create-event'),
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text('New Event',
                style: TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600, color: Colors.white)),
          )
        : null,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isOrganizer;
  const _EmptyState({required this.isOrganizer});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text('No events found.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontFamily: 'Poppins')),
          if (isOrganizer) ...[
            const SizedBox(height: 8),
            const Text('Tap + to create a new event.', style: TextStyle(color: AppColors.textSecondary, fontFamily: 'Poppins')),
          ],
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final String eventName;
  final DateTime date;
  final int capacity;
  final int checkedIn;
  final VoidCallback onTap;

  const _EventCard({
    required this.eventName,
    required this.date,
    required this.capacity,
    required this.checkedIn,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder, width: 0.8),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(eventName,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700, fontSize: 16,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(DateFormat('dd MMM yyyy, hh:mm a').format(date),
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: AppColors.textSecondary)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.people_rounded, size: 14, color: AppColors.primary),
            const SizedBox(width: 6),
            Text('$checkedIn / $capacity Checked In',
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ]),
        ]),
      ),
    );
  }
}

// End of file
