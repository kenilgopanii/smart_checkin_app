// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/events/events_screen.dart';
import '../../presentation/screens/events/event_setup_screen.dart';
import '../../presentation/screens/checkin/checkin_screen.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/logs/logs_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../constants/app_constants.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String events = '/events';
  static const String eventSetup = '/events/setup';
  static const String eventEdit = '/events/edit';
  static const String checkin = '/checkin';
  static const String dashboard = '/dashboard';
  static const String logs = '/logs';
  static const String settings = '/settings';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.events,
        name: 'events',
        builder: (context, state) => const EventsScreen(),
      ),
      GoRoute(
        path: AppRoutes.eventSetup,
        name: 'eventSetup',
        builder: (context, state) {
          final eventId = state.uri.queryParameters['id'];
          return EventSetupScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: AppRoutes.checkin,
        name: 'checkin',
        builder: (context, state) {
          final eventId = state.uri.queryParameters['eventId'] ?? '';
          return CheckinScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: 'dashboard',
        builder: (context, state) {
          final eventId = state.uri.queryParameters['eventId'] ?? '';
          return DashboardScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: AppRoutes.logs,
        name: 'logs',
        builder: (context, state) {
          final eventId = state.uri.queryParameters['eventId'] ?? '';
          return LogsScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Route not found: ${state.uri}'),
      ),
    ),
  );
});
