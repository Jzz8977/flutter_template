import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

import '../../features/auth/state/auth_notifier.dart';
import '../config/env.dart';
import '../logger/app_logger.dart';
import '../storage/secure_storage_service.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';

part 'dio_client.g.dart';

@Riverpod(keepAlive: true)
RefreshTokensCallback refreshTokensCallback(Ref ref) {
  return () async {
    return ref.read(authProvider.notifier).tryRefresh();
  };
}

@Riverpod(keepAlive: true)
OnAuthFailureCallback onAuthFailureCallback(Ref ref) {
  return () async {
    AppLogger.warning('Auth failure: kicking user out');
    await ref.read(authProvider.notifier).kickOut();
  };
}

@Riverpod(keepAlive: true)
MemCacheStore cacheStore(Ref ref) {
  final store = MemCacheStore();
  ref.onDispose(store.close);
  return store;
}

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  final refresh = ref.watch(refreshTokensCallbackProvider);
  final onFailure = ref.watch(onAuthFailureCallbackProvider);
  final cacheStore = ref.watch(cacheStoreProvider);

  final auth = AuthInterceptor(
    secureStorage: secureStorage,
    refreshTokens: refresh,
    onAuthFailure: onFailure,
  );

  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      contentType: 'application/json',
      responseType: ResponseType.json,
    ),
  );

  dio.interceptors.addAll([
    auth,
    DioCacheInterceptor(
      options: CacheOptions(
        store: cacheStore,
        // 默认不缓存，由业务调用方 per-request 通过 extra 开启
        policy: CachePolicy.noCache,
        hitCacheOnErrorCodes: const [],
        hitCacheOnNetworkFailure: false,
        maxStale: const Duration(days: 1),
        priority: CachePriority.normal,
      ),
    ),
    TalkerDioLogger(
      talker: AppLogger.talker,
      settings: const TalkerDioLoggerSettings(
        printRequestHeaders: false,
        printResponseHeaders: false,
        printResponseMessage: true,
      ),
    ),
    ErrorInterceptor(),
  ]);

  auth.attach(dio);
  return dio;
}
