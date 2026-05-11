import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/env.dart';
import '../core/logger/app_logger.dart';
import '../core/notification/fcm_service.dart';
import '../core/storage/prefs_service.dart';
import 'app.dart';

Future<void> bootstrap({required Flavor flavor}) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.setupErrorHandlers();
  await Env.load(flavor);
  AppLogger.info(
    'Bootstrap | flavor=$flavor | API=${Env.apiBaseUrl} | WS=${Env.wsUrl}',
  );

  final prefs = await SharedPreferences.getInstance();
  await const FcmService().init();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const App(),
    ),
  );
}
