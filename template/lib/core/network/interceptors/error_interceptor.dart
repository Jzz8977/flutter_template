import 'package:dio/dio.dart';

import '../../ui/app_toast.dart';
import '../failure_mapper.dart';

class ErrorInterceptor extends Interceptor {
  /// 关闭/开启错误 Toast（默认开启）
  static const String kShowErrorToast = 'showErrorToast';

  /// 关闭/开启成功 Toast（默认关闭）
  static const String kShowSuccessToast = 'showSuccessToast';

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final data = response.data;
    if (data is Map<String, dynamic> && data.containsKey('code')) {
      final code = (data['code'] as num?)?.toInt() ?? -1;
      final message = data['message'] as String?;
      final extra = response.requestOptions.extra;

      if (code == 200) {
        if (extra[kShowSuccessToast] == true &&
            message != null &&
            message.isNotEmpty) {
          AppToast.success(message);
        }
      } else {
        if (extra[kShowErrorToast] != false &&
            message != null &&
            message.isNotEmpty) {
          AppToast.warning(message);
        }
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // 401 留给 AuthInterceptor 处理，这里不弹 toast。
    if (err.response?.statusCode == 401) {
      return handler.next(err);
    }

    final extra = err.requestOptions.extra;
    if (extra[ErrorInterceptor.kShowErrorToast] != false) {
      final failure = failureFromDio(err);
      AppToast.error(failure.message);
    }
    handler.next(err);
  }
}
