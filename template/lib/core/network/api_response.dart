/// 后端统一返回结构（对齐 one/NestJS）：
/// ```
/// { "code": 200, "message": "success", "content": ... }
/// ```
/// 业务错误时 code 为 HTTP 状态码，content 可能是字段错误详情或 null。
class ApiResponse<T> {
  const ApiResponse({
    required this.code,
    this.message,
    this.data,
  });

  final int code;
  final String? message;
  final T? data;

  bool get isSuccess => code == 200;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    final raw = json['content'];
    return ApiResponse<T>(
      code: (json['code'] as num?)?.toInt() ?? -1,
      message: json['message'] as String?,
      data: raw == null ? null : fromJsonT(raw),
    );
  }
}
