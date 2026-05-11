import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../error/failure.dart';
import 'dio_client.dart' show dioProvider;
import 'failure_mapper.dart';
import 'interceptors/error_interceptor.dart';

part 'upload_service.g.dart';

typedef UploadProgress = void Function(double progress);

class UploadService {
  const UploadService(this._dio);

  final Dio _dio;

  /// 上传本地文件，返回服务端给的 URL。
  Future<String> uploadFile({
    required String path,
    required String filePath,
    String fieldName = 'file',
    String? filename,
    Map<String, dynamic>? data,
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  }) async {
    final formData = FormData.fromMap({
      ...?data,
      fieldName:
          await MultipartFile.fromFile(filePath, filename: filename),
    });
    return _doUpload(
      path: path,
      formData: formData,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }

  /// 上传内存字节（Web / 拍照后的 bytes）。
  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    required String filename,
    String fieldName = 'file',
    Map<String, dynamic>? data,
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  }) async {
    final formData = FormData.fromMap({
      ...?data,
      fieldName: MultipartFile.fromBytes(bytes, filename: filename),
    });
    return _doUpload(
      path: path,
      formData: formData,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }

  Future<String> _doUpload({
    required String path,
    required FormData formData,
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: formData,
        options: Options(extra: {ErrorInterceptor.kShowErrorToast: true}),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
        cancelToken: cancelToken,
      );
      return _extractUrl(response.data);
    } on DioException catch (e) {
      throw failureFromDio(e);
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnknownFailure(e.toString());
    }
  }

  String _extractUrl(Object? raw) {
    if (raw is Map<String, dynamic>) {
      final code = (raw['code'] as num?)?.toInt() ?? -1;
      if (code != 0) {
        throw BusinessFailure(
          code: code,
          message: (raw['message'] as String?) ?? 'Upload failed',
        );
      }
      final data = raw['data'];
      if (data is String) return data;
      if (data is Map<String, dynamic>) {
        final url = data['url'];
        if (url is String) return url;
      }
    }
    if (raw is String) return raw;
    throw const UnknownFailure('Invalid upload response');
  }
}

@Riverpod(keepAlive: true)
UploadService uploadService(Ref ref) {
  return UploadService(ref.watch(dioProvider));
}
