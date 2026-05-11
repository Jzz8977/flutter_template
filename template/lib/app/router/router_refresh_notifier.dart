import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/state/auth_notifier.dart';
import '../../features/auth/state/auth_state.dart';

part 'router_refresh_notifier.g.dart';

/// 把 Riverpod 的 [AuthNotifier] 改造成 [Listenable]，
/// 用于 GoRouter 的 `refreshListenable`。
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<AuthState>>(
      authProvider,
      (_, _) => notifyListeners(),
    );
  }
}

@Riverpod(keepAlive: true)
RouterRefreshNotifier routerRefreshNotifier(Ref ref) {
  return RouterRefreshNotifier(ref);
}
