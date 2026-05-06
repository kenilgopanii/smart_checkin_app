import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'data/models/event_model.dart';
import 'data/models/event_model.g.dart';
import 'data/models/participant_model.dart';
import 'data/models/participant_model.g.dart';
import 'data/models/checkin_log_model.dart';
import 'data/models/checkin_log_model.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Initialize Hive
  await Hive.initFlutter();

  // Register typed adapters (manually written .g.dart files)
  Hive.registerAdapter(EventModelAdapter());
  Hive.registerAdapter(ParticipantModelAdapter());
  Hive.registerAdapter(CheckinLogModelAdapter());

  // Open typed Hive boxes
  await Hive.openBox<EventModel>(AppConstants.eventsBox);
  await Hive.openBox<ParticipantModel>(AppConstants.participantsBox);
  await Hive.openBox<CheckinLogModel>(AppConstants.checkinsBox);
  await Hive.openBox(AppConstants.settingsBox);

  runApp(
    const ProviderScope(
      child: SmartCheckinApp(),
    ),
  );
}

class SmartCheckinApp extends ConsumerWidget {
  const SmartCheckinApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
