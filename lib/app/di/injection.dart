// lib/app/di/injection.dart
//
// PURPOSE: Dependency Injection container.
// All Riverpod providers that wire up services, repositories, and
// use-cases are re-exported here so features only need one import.

export '../../database/hive/hive_service.dart';
export '../../modules/offline_sync/providers/sync_provider.dart';
export '../../features/events/providers/event_provider.dart';
export '../../features/checkin/providers/checkin_provider.dart';
export '../../features/participants/providers/participant_provider.dart';
export '../../features/logs/providers/logs_provider.dart';
export '../../features/settings/providers/settings_provider.dart';
export '../../features/dashboard/providers/dashboard_provider.dart';
