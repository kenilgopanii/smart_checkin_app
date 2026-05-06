// lib/app/routes/app_routes.dart
//
// PURPOSE: Single source of truth for all route path strings.
// Never hard-code route strings in widgets — always reference this class.

class AppRoutes {
  AppRoutes._();

  static const String splash     = '/';
  static const String login      = '/login';
  static const String events     = '/events';
  static const String eventSetup = '/events/setup';
  static const String checkin    = '/checkin';
  static const String dashboard  = '/dashboard';
  static const String logs       = '/logs';
  static const String settings   = '/settings';
}
