import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

import '../error/failure.dart';
import '../logger/app_logger.dart';
import '../network/dio_client.dart' show dioProvider;
import '../network/failure_mapper.dart';
import 'file_downloader.dart';

part 'file_service.g.dart';

class FileService {
  const FileService(this._dio);

  final Dio _dio;

  /// 下载 URL 到字节流。可选进度回调。
  Future<Uint8List> downloadBytes(
    String url, {
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          extra: {'skipAuth': false},
        ),
        onReceiveProgress: (received, total) {
          if (total > 0) onProgress?.call(received / total);
        },
        cancelToken: cancelToken,
      );
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (e) {
      throw failureFromDio(e);
    } catch (e) {
      throw UnknownFailure(e.toString());
    }
  }

  /// 保存字节到本地（Mobile）/ 浏览器下载（Web）。
  /// 返回 Web 端：filename；Mobile：文件绝对路径。
  Future<String> saveBytes(
    Uint8List bytes,
    String filename, {
    String? mimeType,
  }) {
    return downloadBytes_(bytes, filename, mimeType: mimeType);
  }

  /// 下载并保存 URL。
  Future<String> saveUrl(
    String url, {
    required String filename,
    String? mimeType,
    void Function(double progress)? onProgress,
  }) async {
    final bytes = await downloadBytes(url, onProgress: onProgress);
    return saveBytes(bytes, filename, mimeType: mimeType);
  }

  /// 调用系统打开本地文件（Mobile）。Web 端忽略。
  Future<void> openLocal(String path) async {
    if (kIsWeb) {
      AppLogger.warning('FileService.openLocal not supported on web');
      return;
    }
    final result = await OpenFilex.open(path);
    if (result.type != ResultType.done) {
      AppLogger.warning('OpenFilex result: ${result.type} ${result.message}');
    }
  }

  /// 通过系统分享菜单分享文件。
  Future<void> shareFile(String path, {String? text, String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path)], text: text, subject: subject),
    );
  }

  Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}

// 注：用 alias 避免和实例方法重名
Future<String> downloadBytes_(
  Uint8List bytes,
  String filename, {
  String? mimeType,
}) =>
    downloadBytes(bytes, filename, mimeType: mimeType);

@Riverpod(keepAlive: true)
FileService fileService(Ref ref) {
  return FileService(ref.watch(dioProvider));
}
