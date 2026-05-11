import 'package:dio/dio.dart';

import '../error/failure.dart';

Failure failureFromDio(DioException e) {
  final response = e.response;
  final responseMessage = _extractMessage(response);

  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const TimeoutFailure();
    case DioExceptionType.cancel:
      return const CancelledFailure();
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badCertificate:
      return NetworkFailure(responseMessage ?? 'Bad certificate');
    case DioExceptionType.unknown:
      if (response == null) {
        return NetworkFailure(responseMessage ?? e.message ?? 'Network error');
      }
      return _failureFromStatus(response.statusCode, responseMessage);
    case DioExceptionType.badResponse:
      return _failureFromStatus(response?.statusCode, responseMessage);
  }
}

Failure _failureFromStatus(int? status, String? message) {
  if (status == null) {
    return UnknownFailure(message ?? 'Unknown error');
  }
  if (status == 401) {
    return UnauthorizedFailure(message ?? 'Unauthorized');
  }
  if (status == 403) {
    return ForbiddenFailure(message ?? 'Forbidden');
  }
  if (status == 404) {
    return NotFoundFailure(message ?? 'Not found');
  }
  if (status >= 500) {
    return ServerFailure(
      statusCode: status,
      message: message ?? 'Server error',
    );
  }
  return ServerFailure(statusCode: status, message: message ?? 'Request failed');
}

String? _extractMessage(Response<dynamic>? response) {
  final data = response?.data;
  if (data is Map<String, dynamic>) {
    final m = data['message'];
    if (m is String && m.isNotEmpty) return m;
  }
  return null;
}
