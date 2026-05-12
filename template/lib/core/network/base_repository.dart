import 'package:dio/dio.dart';

import '../error/failure.dart';
import 'api_response.dart';
import 'failure_mapper.dart';

abstract class BaseRepository {
  const BaseRepository(this.dio);

  final Dio dio;

  /// 解析返回结构 `{code, message, data}`，code != 0 抛 [BusinessFailure]。
  Future<T> request<T>({
    required Future<Response<dynamic>> Function() call,
    required T Function(Object? json) fromData,
  }) async {
    try {
      final response = await call();
      final raw = response.data;
      if (raw is! Map<String, dynamic>) {
        throw const UnknownFailure('Invalid response shape');
      }
      final api = ApiResponse<T>.fromJson(raw, fromData);
      if (!api.isSuccess) {
        throw BusinessFailure(
          code: api.code,
          message: api.message ?? 'Operation failed',
        );
      }
      if (api.data == null) {
        throw const UnknownFailure('Missing data');
      }
      return api.data as T;
    } on DioException catch (e) {
      throw failureFromDio(e);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnknownFailure(e.toString());
    }
  }

  /// 仅校验业务码、不解析 data。
  Future<void> requestVoid({
    required Future<Response<dynamic>> Function() call,
  }) async {
    try {
      final response = await call();
      final raw = response.data;
      if (raw is Map<String, dynamic> && raw.containsKey('code')) {
        final code = (raw['code'] as num?)?.toInt() ?? -1;
        if (code != 200) {
          throw BusinessFailure(
            code: code,
            message: (raw['message'] as String?) ?? 'Operation failed',
          );
        }
      }
    } on DioException catch (e) {
      throw failureFromDio(e);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnknownFailure(e.toString());
    }
  }
}
