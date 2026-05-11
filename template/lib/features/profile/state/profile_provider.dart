import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/user_model.dart';
import '../data/user_repository.dart';

part 'profile_provider.g.dart';

@riverpod
class ProfileNotifier extends _$ProfileNotifier {
  @override
  Future<User> build() async {
    return ref.watch(userRepositoryProvider).getProfile();
  }

  Future<void> updateProfile({
    String? nickname,
    String? bio,
    Gender? gender,
    DateTime? birthday,
    String? email,
    String? phone,
  }) async {
    final repo = ref.read(userRepositoryProvider);
    state = const AsyncLoading();
    try {
      final updated = await repo.updateProfile(
        nickname: nickname,
        bio: bio,
        gender: gender,
        birthday: birthday,
        email: email,
        phone: phone,
      );
      state = AsyncData(updated);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> setAvatar(String url) async {
    final current = state.asData?.value;
    if (current != null) {
      state = AsyncData(current.copyWith(avatar: url));
    } else {
      ref.invalidateSelf();
    }
  }

  void refresh() => ref.invalidateSelf();
}
