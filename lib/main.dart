import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'shared/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'app/routes/app_router.dart';
import 'modules/firebase/services/firebase_service.dart';
import 'app/providers/app_providers.dart'; // To access the sync provider for auto-start

Future<void> main() async {
  // 1. Flutter Engine Initialization
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Lock Orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 3. Status Bar Styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // 4. Firebase Cloud Backend
  await FirebaseService.initialize();

  // 5. Hive Local Offline-First Storage
  await Hive.initFlutter();

  // Open dynamic Hive boxes
  await Hive.openBox(AppConstants.eventsBox);
  await Hive.openBox(AppConstants.participantsBox);
  await Hive.openBox(AppConstants.checkinsBox);
  await Hive.openBox(AppConstants.syncQueueBox);
  await Hive.openBox(AppConstants.settingsBox);

  // 6. Run App with Riverpod Scope
  runApp(
    const ProviderScope(
      child: SmartCheckinApp(),
    ),
  );
}

class SmartCheckinApp extends ConsumerStatefulWidget {
  const SmartCheckinApp({super.key});

  @override
  ConsumerState<SmartCheckinApp> createState() => _SmartCheckinAppState();
}

class _SmartCheckinAppState extends ConsumerState<SmartCheckinApp> {
  @override
  void initState() {
    super.initState();
    // 7. Auto-start the Offline Sync Engine
    // By reading the provider once at app startup, we force Riverpod 
    // to instantiate the SyncNotifier. This immediately activates its 
    // internet connectivity listeners and periodic background queue flushing.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(syncProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Smart Check-in',
      debugShowCheckedModeBanner: false,
      
      // 8. Material 3 Theme Integration
      theme: AppTheme.darkTheme,
      
      // 9. GoRouter Setup
      routerConfig: appRouter,
    );
  }
}
