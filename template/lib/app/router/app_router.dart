import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/ui/global_keys.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/auth/state/auth_notifier.dart';
import '../../features/auth/state/auth_state.dart';
import '../../features/camera/camera_page.dart';
import '../../features/chat/chat_list_page.dart';
import '../../features/chat/presentation/chat_room_page.dart';
import '../../features/file_manager/file_list_page.dart';
import '../../features/home/home_page.dart';
import '../../features/model_viewer/model_viewer_page.dart';
import '../../features/pdf_viewer/pdf_viewer_page.dart';
import '../../features/profile/presentation/about_page.dart';
import '../../features/profile/presentation/avatar_page.dart';
import '../../features/profile/presentation/change_password_page.dart';
import '../../features/profile/presentation/profile_edit_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/showcase/dialog_showcase_page.dart';
import '../../features/showcase/form_showcase_page.dart';
import '../../features/showcase/loading_showcase_page.dart';
import '../../features/showcase/showcase_home_page.dart';
import '../../features/showcase/toast_showcase_page.dart';
import 'main_shell.dart';
import 'route_names.dart';
import 'router_refresh_notifier.dart';

part 'app_router.g.dart';

const _publicRoutes = <String>{
  RoutePaths.login,
  RoutePaths.register,
  RoutePaths.forgotPassword,
};

const _authEntryRoutes = <String>{
  RoutePaths.login,
  RoutePaths.register,
  RoutePaths.forgotPassword,
};

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refreshNotifier = ref.watch(routerRefreshProvider);
  // 让 ref 持有 authProvider，保证它在 splash 期间被实例化并开始 build。
  ref.watch(authProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    refreshListenable: refreshNotifier,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.matchedLocation;

      // 鉴权状态尚未就绪：停留在 splash。
      if (auth.isLoading) {
        return loc == RoutePaths.splash ? null : RoutePaths.splash;
      }

      // hasError 或 hasValue 都视为"已就绪"。错误等同未登录。
      final isAuthed = auth.hasValue && auth.value!.isAuthenticated;

      // splash 上一旦就绪就跳走
      if (loc == RoutePaths.splash) {
        return isAuthed ? RoutePaths.home : RoutePaths.login;
      }

      final isPublic = _publicRoutes.contains(loc);
      if (!isAuthed && !isPublic) return RoutePaths.login;
      if (isAuthed && _authEntryRoutes.contains(loc)) return RoutePaths.home;
      return null;
    },
    errorBuilder: (context, state) => _NotFoundPage(uri: state.uri.toString()),
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (_, _) => const SplashPage(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (_, _) => const LoginPage(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (_, _) => const RegisterPage(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        name: RouteNames.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.home,
              name: RouteNames.home,
              builder: (_, _) => const HomePage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.chat,
              name: RouteNames.chat,
              builder: (_, _) => const ChatListPage(),
              routes: [
                GoRoute(
                  path: RoutePaths.chatRoom,
                  name: RouteNames.chatRoom,
                  builder: (_, state) => ChatRoomPage(
                    roomId: state.pathParameters['roomId']!,
                    title: state.extra as String?,
                  ),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.files,
              name: RouteNames.files,
              builder: (_, _) => const FileListPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.profile,
              name: RouteNames.profile,
              builder: (_, _) => const ProfilePage(),
              routes: [
                GoRoute(
                  path: RoutePaths.profileEdit,
                  name: RouteNames.profileEdit,
                  builder: (_, _) => const ProfileEditPage(),
                ),
                GoRoute(
                  path: RoutePaths.profileAvatar,
                  name: RouteNames.profileAvatar,
                  builder: (_, _) => const AvatarPage(),
                ),
                GoRoute(
                  path: RoutePaths.profileChangePassword,
                  name: RouteNames.profileChangePassword,
                  builder: (_, _) => const ChangePasswordPage(),
                ),
                GoRoute(
                  path: RoutePaths.profileAbout,
                  name: RouteNames.profileAbout,
                  builder: (_, _) => const AboutPage(),
                ),
              ],
            ),
          ]),
        ],
      ),
      GoRoute(
        path: RoutePaths.settings,
        name: RouteNames.settings,
        builder: (_, _) => const SettingsPage(),
      ),
      GoRoute(
        path: RoutePaths.pdfViewer,
        name: RouteNames.pdfViewer,
        builder: (_, state) => PdfViewerPage(
          url: state.uri.queryParameters['url'] ?? '',
          title: state.uri.queryParameters['title'],
        ),
      ),
      GoRoute(
        path: RoutePaths.modelViewer,
        name: RouteNames.modelViewer,
        builder: (_, state) => ModelViewerPage(
          src: state.uri.queryParameters['src'] ?? '',
          title: state.uri.queryParameters['title'],
        ),
      ),
      GoRoute(
        path: RoutePaths.camera,
        name: RouteNames.camera,
        builder: (_, _) => const CameraPage(),
      ),
      GoRoute(
        path: RoutePaths.showcase,
        name: RouteNames.showcase,
        builder: (_, _) => const ShowcaseHomePage(),
        routes: [
          GoRoute(
            path: RoutePaths.showcaseForms,
            name: RouteNames.showcaseForms,
            builder: (_, _) => const FormShowcasePage(),
          ),
          GoRoute(
            path: RoutePaths.showcaseToast,
            name: RouteNames.showcaseToast,
            builder: (_, _) => const ToastShowcasePage(),
          ),
          GoRoute(
            path: RoutePaths.showcaseDialog,
            name: RouteNames.showcaseDialog,
            builder: (_, _) => const DialogShowcasePage(),
          ),
          GoRoute(
            path: RoutePaths.showcaseLoading,
            name: RouteNames.showcaseLoading,
            builder: (_, _) => const LoadingShowcasePage(),
          ),
        ],
      ),
    ],
  );
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage({required this.uri});
  final String uri;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('404')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.broken_image, size: 64),
              const SizedBox(height: 12),
              Text('Page not found:\n$uri', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.goNamed(RouteNames.home),
                child: const Text('Go home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
