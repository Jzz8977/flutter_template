import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../logger/app_logger.dart';

part 'fcm_service.g.dart';

/// FCM 推送服务占位。
///
/// 实际接入步骤参考 README：
/// 1. 在 Firebase Console 创建项目，下载 `google-services.json` / `GoogleService-Info.plist`。
/// 2. `dart pub global activate flutterfire_cli && flutterfire configure`，生成 `firebase_options.dart`。
/// 3. 在 [init] 里反注释 `Firebase.initializeApp` / `FirebaseMessaging` 部分。
class FcmService {
  const FcmService();

  Future<void> init() async {
    if (kIsWeb) {
      AppLogger.info('FCM: web requires service worker config; skipping stub init.');
      return;
    }
    AppLogger.info('FCM stub init. See README for real Firebase setup.');
    // TODO(Phase 6.7): 启用真实 FCM 时反注释：
    // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // final messaging = FirebaseMessaging.instance;
    // await messaging.requestPermission();
    // final token = await messaging.getToken();
    // AppLogger.info('FCM token: $token');
    // FirebaseMessaging.onMessage.listen((msg) {
    //   AppLogger.info('Foreground FCM: ${msg.notification?.title}');
    // });
  }

  /// 拉取 token：未接入时返回 null。
  Future<String?> getToken() async => null;
}

@Riverpod(keepAlive: true)
FcmService fcmService(Ref ref) {
  return const FcmService();
}
