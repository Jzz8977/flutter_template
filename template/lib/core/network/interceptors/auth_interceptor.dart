import 'package:dio/dio.dart';

import '../../storage/secure_storage_service.dart';

typedef RefreshTokensCallback = Future<bool> Function();
typedef OnAuthFailureCallback = Future<void> Function();

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this.secureStorage,
    required this.refreshTokens,
    required this.onAuthFailure,
  });

  final SecureStorageService secureStorage;
  final RefreshTokensCallback refreshTokens;
  final OnAuthFailureCallback onAuthFailure;

  static const String kSkipAuth = 'skipAuth';
  static const String _kRetried = '_authRetried';

  Dio? _dio;
  void attach(Dio dio) => _dio = dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[kSkipAuth] != true) {
      final token = await secureStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    if (err.requestOptions.extra[_kRetried] == true) {
      await onAuthFailure();
      return handler.next(err);
    }

    final refreshed = await refreshTokens();
    final dio = _dio;
    if (!refreshed || dio == null) {
      await onAuthFailure();
      return handler.next(err);
    }

    final newToken = await secureStorage.getAccessToken();
    final retryOpts = err.requestOptions..extra[_kRetried] = true;
    if (newToken != null && newToken.isNotEmpty) {
      retryOpts.headers['Authorization'] = 'Bearer $newToken';
    }

    try {
      final response = await dio.fetch<dynamic>(retryOpts);
      return handler.resolve(response);
    } catch (_) {
      await onAuthFailure();
      return handler.next(err);
    }
  }
}
