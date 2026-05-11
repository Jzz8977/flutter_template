/// 后端统一返回结构：
/// ```
/// { "code": 0, "message": "...", "data": ... }
/// ```
class ApiResponse<T> {
  const ApiResponse({
    required this.code,
    this.message,
    this.data,
  });

  final int code;
  final String? message;
  final T? data;

  bool get isSuccess => code == 0;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    final raw = json['data'];
    return ApiResponse<T>(
      code: (json['code'] as num?)?.toInt() ?? -1,
      message: json['message'] as String?,
      data: raw == null ? null : fromJsonT(raw),
    );
  }
}
