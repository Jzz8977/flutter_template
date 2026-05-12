import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/failure.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/network/dio_client.dart' show dioProvider;
import 'user_model.dart';

part 'user_repository.g.dart';

class UserRepository extends BaseRepository {
  const UserRepository(super.dio);

  /// 拉当前登录用户。对接 one 的 `GET /auth/me`。
  /// one 不返回 username/phone/gender/birthday，缺失字段置空。
  Future<User> getProfile() {
    return request<User>(
      call: () => dio.get<dynamic>('/auth/me'),
      fromData: (json) {
        final m = json as Map<String, dynamic>;
        final id = m['id'] as String;
        final email = m['email'] as String?;
        return User(
          id: id,
          username: email ?? id,
          nickname: m['nickname'] as String?,
          avatar: m['avatar'] as String?,
          email: email,
          bio: m['bio'] as String?,
          createdAt: m['createdAt'] is String
              ? DateTime.tryParse(m['createdAt'] as String)
              : null,
        );
      },
    );
  }

  /// 更新昵称 / 头像 URL / 简介。one 只支持这三个字段。
  /// 返回值是更新后的完整 User —— PATCH 后再走一次 /auth/me。
  Future<User> updateProfile({
    String? nickname,
    String? bio,
    String? avatar,
    Gender? gender,
    DateTime? birthday,
    String? email,
    String? phone,
  }) async {
    // gender / birthday / email / phone 在 one 后端不支持，静默忽略。
    await requestVoid(
      call: () => dio.patch<dynamic>(
        '/users/me/profile',
        data: {
          'nickname': ?nickname,
          'bio': ?bio,
          'avatar': ?avatar,
        },
      ),
    );
    return getProfile();
  }

  /// one 后端目前没有头像上传端点，需要前端走对象存储签名 URL 或后端补接口。
  Future<String> uploadAvatar({
    required String filePath,
    String? filename,
  }) {
    throw const BusinessFailure(
      code: 501,
      message: 'one 后端暂未实现头像上传，请先接入对象存储',
    );
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    return requestVoid(
      call: () => dio.post<dynamic>('/auth/change-password', data: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      }),
    );
  }
}

@Riverpod(keepAlive: true)
UserRepository userRepository(Ref ref) {
  return UserRepository(ref.watch(dioProvider));
}
