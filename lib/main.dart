import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'shared/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'app/routes/app_router.dart';
import 'modules/firebase/services/firebase_service.dart';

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

  // Initialize Firebase
  await FirebaseService.initialize();

  // Initialize Hive
  await Hive.initFlutter();

  // Open untyped Hive boxes (using dynamic Maps as per our architecture)
  await Hive.openBox(AppConstants.eventsBox);
  await Hive.openBox(AppConstants.participantsBox);
  await Hive.openBox(AppConstants.checkinsBox);
  await Hive.openBox(AppConstants.syncQueueBox);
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
    return MaterialApp.router(
      title: 'Smart Check-in',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
