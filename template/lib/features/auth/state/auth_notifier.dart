import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/secure_storage_service.dart';
import '../data/auth_repository.dart';
import 'auth_state.dart';

part 'auth_notifier.g.dart';

@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<AuthState> build() async {
    final token = await ref.read(secureStorageServiceProvider).getAccessToken();
    if (token != null && token.isNotEmpty) {
      return const AuthState.authenticated();
    }
    return const AuthState.unauthenticated();
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final storage = ref.read(secureStorageServiceProvider);
    try {
      final tokens = await repo.login(username: username, password: password);
      await storage.setAccessToken(tokens.accessToken);
      await storage.setRefreshToken(tokens.refreshToken);
      state = const AsyncData(AuthState.authenticated());
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> register({
    required String username,
    required String password,
    String? email,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(authRepositoryProvider);
    final storage = ref.read(secureStorageServiceProvider);
    try {
      final tokens = await repo.register(
        username: username,
        password: password,
        email: email,
      );
      await storage.setAccessToken(tokens.accessToken);
      await storage.setRefreshToken(tokens.refreshToken);
      state = const AsyncData(AuthState.authenticated());
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> logout() async {
    final storage = ref.read(secureStorageServiceProvider);
    final repo = ref.read(authRepositoryProvider);
    try {
      await repo.logout();
    } catch (_) {
      // 失败也要清本地
    }
    await storage.clear();
    state = const AsyncData(AuthState.unauthenticated());
  }

  /// Dio 401 时调用：刷新成功返回 true，失败返回 false。
  Future<bool> tryRefresh() async {
    final storage = ref.read(secureStorageServiceProvider);
    final refresh = await storage.getRefreshToken();
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final tokens =
          await ref.read(authRepositoryProvider).refreshToken(refresh);
      await storage.setAccessToken(tokens.accessToken);
      if (tokens.refreshToken != null) {
        await storage.setRefreshToken(tokens.refreshToken);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Dio 401 刷新失败时调用：清 token + 进入未登录态（router 自动跳 /login）。
  Future<void> kickOut() async {
    await ref.read(secureStorageServiceProvider).clear();
    state = const AsyncData(AuthState.unauthenticated());
  }
}
