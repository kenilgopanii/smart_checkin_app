import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/main_scaffold.dart';
import '../../features/events/screens/events_list_screen.dart';
import '../../features/events/screens/event_setup_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/checkin/screens/checkin_screen.dart';
import '../../features/logs/screens/logs_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorDashboardKey = GlobalKey<NavigatorState>(debugLabel: 'shellDashboard');
final shellNavigatorCheckinKey = GlobalKey<NavigatorState>(debugLabel: 'shellCheckin');
final shellNavigatorLogsKey = GlobalKey<NavigatorState>(debugLabel: 'shellLogs');
final shellNavigatorSettingsKey = GlobalKey<NavigatorState>(debugLabel: 'shellSettings');

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/login',
  routes: [
    // Login Screen
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),

    // Register Screen
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    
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
    GoRoute(
      path: '/event/:id',
      builder: (context, state) => const Scaffold(body: Center(child: CircularProgressIndicator())),
      redirect: (context, state) {
        if (state.matchedLocation == '/event/${state.pathParameters['id']}') {
          return '/event/${state.pathParameters['id']}/dashboard';
        }
        return null;
      },
      routes: [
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
                  path: 'dashboard',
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
                  path: 'checkin',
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
                  path: 'logs',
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
                  path: 'settings',
                  builder: (context, state) {
                    return const SettingsScreen();
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
