import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../logger/app_logger.dart';
import '../network/dio_client.dart' show cacheStoreProvider;

part 'cache_service.g.dart';

class CacheService {
  const CacheService(this._cacheStore);

  final CacheStore _cacheStore;

  /// 清空 Dio HTTP 缓存 + 图片缓存。不动 token / 偏好设置。
  Future<void> clearAll() async {
    await _cacheStore.clean();
    try {
      await DefaultCacheManager().emptyCache();
    } catch (e) {
      if (kDebugMode) AppLogger.warning('Image cache clear: $e');
    }
  }
}

@Riverpod(keepAlive: true)
CacheService cacheService(Ref ref) {
  return CacheService(ref.watch(cacheStoreProvider));
}
