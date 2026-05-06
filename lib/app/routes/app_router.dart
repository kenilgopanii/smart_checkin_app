// lib/app/routes/app_router.dart
//
// PURPOSE: Central navigation hub using GoRouter.
// All route paths live here so any feature can navigate
// without knowing concrete screen classes.

import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_routes.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/events/screens/events_screen.dart';
import '../../features/events/screens/event_setup_screen.dart';
import '../../features/checkin/screens/checkin_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/logs/screens/logs_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.splash,     builder: (c, s) => const SplashScreen()),
      GoRoute(path: AppRoutes.login,      builder: (c, s) => const LoginScreen()),
      GoRoute(path: AppRoutes.events,     builder: (c, s) => const EventsScreen()),
      GoRoute(
        path: AppRoutes.eventSetup,
        builder: (c, s) => EventSetupScreen(
          eventId: s.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.checkin,
        builder: (c, s) => CheckinScreen(
          eventId: s.uri.queryParameters['eventId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (c, s) => DashboardScreen(
          eventId: s.uri.queryParameters['eventId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.logs,
        builder: (c, s) => LogsScreen(
          eventId: s.uri.queryParameters['eventId'] ?? '',
        ),
      ),
      GoRoute(path: AppRoutes.settings,   builder: (c, s) => const SettingsScreen()),
    ],
  );
});
