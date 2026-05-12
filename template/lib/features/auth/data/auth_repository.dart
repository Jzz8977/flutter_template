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

  /// 发送验证码。后端按 phone 维度限流（默认 60s 冷却）。
  Future<void> sendSmsCode(String phone) {
    return requestVoid(
      call: () => dio.post<dynamic>(
        '/auth/sms/send',
        data: {'phone': phone},
        options: Options(extra: {AuthInterceptor.kSkipAuth: true}),
      ),
    );
  }

  /// 手机号 + 验证码登录。命中已有用户则直接登录，否则后端会自动 bootstrap。
  Future<AuthTokens> smsLogin({
    required String phone,
    required String code,
  }) {
    return request<AuthTokens>(
      call: () => dio.post<dynamic>(
        '/auth/sms/login',
        data: {'phone': phone, 'code': code},
        options: Options(extra: {AuthInterceptor.kSkipAuth: true}),
      ),
      fromData: (json) => AuthTokens.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<AuthTokens> refreshToken(String refreshToken) {
    return request<AuthTokens>(
      call: () => dio.post<dynamic>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(extra: {AuthInterceptor.kSkipAuth: true}),
      ),
      fromData: (json) => AuthTokens.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<void> logout(String refreshToken) {
    return requestVoid(
      call: () => dio.post<dynamic>(
        '/auth/logout',
        data: {'refreshToken': refreshToken},
        options: Options(extra: {ErrorInterceptor.kShowErrorToast: false}),
      ),
    );
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepository(ref.watch(dioProvider));
}
