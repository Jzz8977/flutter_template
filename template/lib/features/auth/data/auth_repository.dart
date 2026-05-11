import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/base_repository.dart';
import '../../../core/network/dio_client.dart' show dioProvider;
import '../../../core/network/interceptors/auth_interceptor.dart';
import '../../../core/network/interceptors/error_interceptor.dart';
import 'auth_tokens.dart';

part 'auth_repository.g.dart';

class AuthRepository extends BaseRepository {
  const AuthRepository(super.dio);

  Future<AuthTokens> login({
    required String username,
    required String password,
  }) {
    return request<AuthTokens>(
      call: () => dio.post<dynamic>(
        '/auth/login',
        data: {'username': username, 'password': password},
        options: Options(extra: {AuthInterceptor.kSkipAuth: true}),
      ),
      fromData: (json) => AuthTokens.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<AuthTokens> register({
    required String username,
    required String password,
    String? email,
  }) {
    return request<AuthTokens>(
      call: () => dio.post<dynamic>(
        '/auth/register',
        data: {
          'username': username,
          'password': password,
          'email': ?email,
        },
        options: Options(extra: {AuthInterceptor.kSkipAuth: true}),
      ),
      fromData: (json) => AuthTokens.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<AuthTokens> refreshToken(String refreshToken) {
    return request<AuthTokens>(
      call: () => dio.post<dynamic>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
        options: Options(extra: {AuthInterceptor.kSkipAuth: true}),
      ),
      fromData: (json) => AuthTokens.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<void> logout() {
    return requestVoid(
      call: () => dio.post<dynamic>(
        '/auth/logout',
        options: Options(extra: {ErrorInterceptor.kShowErrorToast: false}),
      ),
    );
  }

  Future<void> forgotPassword({required String email}) {
    return requestVoid(
      call: () => dio.post<dynamic>(
        '/auth/forgot-password',
        data: {'email': email},
        options: Options(extra: {AuthInterceptor.kSkipAuth: true}),
      ),
    );
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepository(ref.watch(dioProvider));
}
