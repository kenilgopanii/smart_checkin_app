// lib/app/routes/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/main_scaffold.dart';
import '../../features/events/screens/events_list_screen.dart';
import '../../features/events/screens/event_setup_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/checkin/screens/checkin_screen.dart';
import '../../features/logs/screens/logs_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorDashboardKey = GlobalKey<NavigatorState>(debugLabel: 'shellDashboard');
final shellNavigatorCheckinKey = GlobalKey<NavigatorState>(debugLabel: 'shellCheckin');
final shellNavigatorLogsKey = GlobalKey<NavigatorState>(debugLabel: 'shellLogs');
final shellNavigatorSettingsKey = GlobalKey<NavigatorState>(debugLabel: 'shellSettings');

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  routes: [
    // Home / Event Selection
    GoRoute(
      path: '/',
      builder: (context, state) => const EventsListScreen(),
    ),
    
    // Create new event
    GoRoute(
      path: '/create-event',
      builder: (context, state) => const EventSetupScreen(),
    ),

    // Stateful nested navigation for a specific event
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainScaffold(navigationShell: navigationShell);
      },
      branches: [
        // Branch 0: Dashboard
        StatefulShellBranch(
          navigatorKey: shellNavigatorDashboardKey,
          routes: [
            GoRoute(
              path: '/event/:id/dashboard',
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                return DashboardScreen(eventId: id);
              },
            ),
          ],
        ),

        // Branch 1: Check-in
        StatefulShellBranch(
          navigatorKey: shellNavigatorCheckinKey,
          routes: [
            GoRoute(
              path: '/event/:id/checkin',
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                final name = state.uri.queryParameters['name'] ?? 'Event';
                return CheckinScreen(eventId: id, eventName: name);
              },
            ),
          ],
        ),

        // Branch 2: Logs
        StatefulShellBranch(
          navigatorKey: shellNavigatorLogsKey,
          routes: [
            GoRoute(
              path: '/event/:id/logs',
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                final name = state.uri.queryParameters['name'] ?? 'Event';
                return LogsScreen(eventId: id, eventName: name);
              },
            ),
          ],
        ),

        // Branch 3: Settings
        StatefulShellBranch(
          navigatorKey: shellNavigatorSettingsKey,
          routes: [
            GoRoute(
              path: '/event/:id/settings',
              builder: (context, state) {
                return const SettingsScreen();
              },
            ),
          ],
        ),
      ],
    ),
  ],
);
