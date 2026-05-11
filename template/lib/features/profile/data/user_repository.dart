import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/base_repository.dart';
import '../../../core/network/dio_client.dart' show dioProvider;
import 'user_model.dart';

part 'user_repository.g.dart';

class UserRepository extends BaseRepository {
  const UserRepository(super.dio);

  Future<User> getProfile() {
    return request<User>(
      call: () => dio.get<dynamic>('/profile'),
      fromData: (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<User> updateProfile({
    String? nickname,
    String? bio,
    Gender? gender,
    DateTime? birthday,
    String? email,
    String? phone,
  }) {
    return request<User>(
      call: () => dio.put<dynamic>(
        '/profile',
        data: {
          'nickname': ?nickname,
          'bio': ?bio,
          'gender': ?gender?.name,
          'birthday': ?birthday?.toIso8601String(),
          'email': ?email,
          'phone': ?phone,
        },
      ),
      fromData: (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 上传头像，返回头像 URL。
  Future<String> uploadAvatar({
    required String filePath,
    String? filename,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: filename),
    });
    return request<String>(
      call: () => dio.post<dynamic>('/profile/avatar', data: formData),
      fromData: (json) {
        if (json is Map<String, dynamic>) return json['url'] as String;
        return json as String;
      },
    );
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    return requestVoid(
      call: () => dio.post<dynamic>('/profile/change-password', data: {
        'old_password': oldPassword,
        'new_password': newPassword,
      }),
    );
  }
}

@Riverpod(keepAlive: true)
UserRepository userRepository(Ref ref) {
  return UserRepository(ref.watch(dioProvider));
}
