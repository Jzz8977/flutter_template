# Flutter 通用模板

Android / iOS / Web 三端通用的 Flutter 起手模板，开箱即用：鉴权、个人中心、聊天、文件、PDF、3D、表单库、全局 UI 服务。

## 平台支持矩阵

| 模块 | Android | iOS | Web | 说明 |
|---|---|---|---|---|
| 主题 / i18n | ✅ | ✅ | ✅ | |
| 鉴权（登录/注册/刷新） | ✅ | ✅ | ✅ | Token 走 secure storage（Web 自动降级到 IndexedDB）|
| 表单库 `shared/forms` | ✅ | ✅ | ✅ | 日期选择 Web 弹日历，移动端走系统 picker |
| 文件上传（进度） | ✅ | ✅ | ✅ | Web 走 bytes，移动端走文件路径 |
| 文件保存 / 导出 | ✅ | ✅ | ✅ | Web 用 Blob + anchor.download |
| 系统打开 / 分享 | ✅ | ✅ | ⚠️ | Web `openLocal` 不支持，`shareText` 走 Web Share API |
| 相机 | ✅ | ✅ | ❌ | Web 端只允许图库 |
| 图库 | ✅ | ✅ | ✅ | |
| PDF | ✅ | ✅ | ✅ | Syncfusion 社区版有水印 |
| 3D 模型 | ✅ | ✅ | ✅ | model_viewer_plus Web 表现最佳 |
| 推送 FCM | 占位 | 占位 | 占位 | 需要 Firebase 配置后开启，见下文 |
| WebSocket 聊天 | ✅ | ✅ | ✅ | 指数退避重连 + 心跳 |

## 快速开始

```bash
# 1. 装依赖
flutter pub get

# 2. 生成 Riverpod / Freezed / json_serializable
dart run build_runner build

# 3. 生成 i18n
flutter gen-l10n

# 4. 运行（dev flavor）
flutter run -t lib/main_dev.dart -d chrome     # Web
flutter run -t lib/main_dev.dart                # 自动选设备
```

## 命令清单

```bash
# 开发
flutter run -t lib/main_dev.dart -d chrome
dart run build_runner watch                     # 监听代码生成
flutter gen-l10n                                # 重新生成 i18n

# 检查
flutter analyze
flutter test

# 生产打包
flutter build apk    --release -t lib/main_prod.dart
flutter build ipa    --release -t lib/main_prod.dart
flutter build web    --release -t lib/main_prod.dart
```

## 目录结构

```
lib/
├── main_dev.dart / main_prod.dart   # Flavor 入口
├── app/
│   ├── bootstrap.dart               # 通用启动：env → logger → prefs → runApp
│   ├── app.dart                     # MaterialApp.router
│   ├── router/                      # go_router + 守卫 + 4 Tab Shell
│   └── theme/                       # M3 明暗双主题 + 语义色 ThemeExtension
├── core/
│   ├── config/env.dart              # Flavor + dotenv
│   ├── cache/cache_service.dart     # 清缓存
│   ├── error/failure.dart           # Sealed Failure 体系
│   ├── file/                        # 跨端下载 / 保存 / 分享
│   ├── logger/                      # talker 封装 + 全局错误捕获
│   ├── media/                       # image_picker 封装 + 权限处理
│   ├── network/                     # Dio + 4 拦截器 + Upload + WebSocket
│   ├── notification/                # FCM 占位
│   ├── permission/                  # 三阶段权限请求 + 跳设置
│   ├── storage/                     # SecureStorage + Prefs
│   └── ui/                          # AppToast / AppDialog / AppLoading + global keys
├── features/
│   ├── auth/                        # AuthRepository + AuthNotifier + 3 页
│   ├── chat/                        # WS + 内存版 ChatStorage + 反向列表
│   ├── camera/                      # 拍照 / 选图
│   ├── file_manager/                # 上传/下载/打开/分享 demo
│   ├── home/                        # 首页占位
│   ├── model_viewer/                # 3D
│   ├── pdf_viewer/                  # PDF
│   ├── profile/                     # 个人中心 + 编辑 + 头像 + 改密 + About
│   ├── settings/                    # 主题 / 语言 / 清缓存 / Showcase / About
│   └── showcase/                    # 表单 + Toast + Dialog + Loading 演示
├── shared/
│   ├── forms/                       # ★ 通用表单组件库（30+ 组件）
│   └── widgets/                     # EmptyState / Skeleton / PagedListView / AppImage / ErrorRetry
└── l10n/                            # ARB 文件 + 生成产物
```

## 常用模块速查

### 全局提示

```dart
AppToast.success('Saved');
AppToast.error('Network error', position: ToastPosition.top);

final ok = await AppDialog.confirm(
  title: 'Delete?',
  message: 'This cannot be undone.',
  isDangerous: true,
);

final user = await AppLoading.runWithLoading(
  () => repo.login(name, pwd),
  message: 'Signing in…',
);
```

### 路由跳转

```dart
import 'package:template/app/router/route_names.dart';

context.goNamed(RouteNames.home);
context.pushNamed(RouteNames.profileEdit);
context.pushNamed(
  RouteNames.pdfViewer,
  queryParameters: {'url': fileUrl},
);
context.pushNamed(
  RouteNames.chatRoom,
  pathParameters: {'roomId': 'general'},
  extra: 'General',
);
```

### 表单

```dart
import 'package:template/shared/forms/forms.dart';

AppForm(
  children: [
    AppFormSection(
      title: 'Basic info',
      children: [
        AppTextField(label: 'Name', value: name, onChanged: ..., required: true),
        AppEmailField(label: 'Email', value: email, onChanged: ...),
        AppDropdown<Gender>(
          label: 'Gender', value: gender, items: Gender.values,
          itemLabel: (g) => g.name, onChanged: ...,
        ),
        AppDatePicker(label: 'Birthday', value: birthday, onChanged: ...),
        AppTextArea(label: 'Bio', value: bio, maxLength: 200, onChanged: ...),
      ],
    ),
  ],
);
```

### 网络请求

```dart
class MyRepo extends BaseRepository {
  const MyRepo(super.dio);

  Future<Foo> getFoo() => request<Foo>(
    call: () => dio.get<dynamic>(
      '/foo',
      options: Options(extra: {
        // 默认 true，置 false 后业务自己处理错误
        ErrorInterceptor.kShowErrorToast: false,
        ErrorInterceptor.kShowSuccessToast: true,
      }),
    ),
    fromData: (json) => Foo.fromJson(json as Map<String, dynamic>),
  );
}

@Riverpod(keepAlive: true)
MyRepo myRepo(Ref ref) => MyRepo(ref.watch(dioProvider));
```

### 文件上传

```dart
final upload = ref.read(uploadServiceProvider);
final url = await upload.uploadFile(
  path: '/files',
  filePath: xfile.path,
  onProgress: (p) => setState(() => _progress = p),
);
```

### WebSocket

```dart
ref.read(webSocketServiceProvider).connect();
final state = ref.watch(webSocketStateControllerProvider); // WsState
ref.read(webSocketServiceProvider).messages.listen(...);
```

### 个人中心数据

```dart
final asyncUser = ref.watch(profileProvider);
asyncUser.when(
  loading: () => const ProfileSkeleton(),
  error: (e, _) => ErrorRetryWidget(onRetry: () => ref.invalidate(profileProvider)),
  data: (user) => ProfileContent(user: user),
);
```

### 通用业务组件

```dart
EmptyState(message: 'Empty', subtitle: 'Pull to refresh');

ListSkeleton(itemCount: 8);

PagedListView<Foo>(
  loader: (page, size) => repo.list(page: page, size: size),
  itemBuilder: (ctx, foo, i) => FooTile(foo),
  separatorBuilder: (_, _) => const Divider(),
);
```

## Firebase / FCM 接入指引

模板中 `core/notification/fcm_service.dart` 默认是 no-op stub。真接入步骤：

1. **在 Firebase Console 创建项目**，添加 Android / iOS / Web 应用。
2. **安装并运行 flutterfire CLI**：

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   会自动下载 `google-services.json` / `GoogleService-Info.plist` 并生成 `lib/firebase_options.dart`。

3. **反注释 `core/notification/fcm_service.dart` 的 init 部分**：

   ```dart
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   final messaging = FirebaseMessaging.instance;
   await messaging.requestPermission();
   ```

4. **Web 端额外配置**：在 `web/index.html` 头部加 Firebase JS SDK，并提供 `firebase-messaging-sw.js` service worker。
5. **iOS APNs**：上传 APNs Auth Key 到 Firebase；`Runner` target 开启 Push Notifications + Background Modes。
6. **Android**：`android/app/google-services.json`，根 `build.gradle` 加 `google-services` 插件。

## 平台原生权限清单

### iOS — `ios/Runner/Info.plist`

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>需要访问图库以选择头像和上传图片</string>
<key>NSCameraUsageDescription</key>
<string>需要使用相机进行拍照</string>
<key>NSMicrophoneUsageDescription</key>
<string>录制视频时需要麦克风</string>
```

### Android — `android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

## 代码规范

1. 所有 model 用 Freezed。
2. 所有 Provider 用 `@riverpod` 注解。
3. 异步状态用 `AsyncNotifier` + `AsyncValue.when()`。
4. 网络层不在页面直接调 Dio，必须走 Repository。
5. 文案禁止硬编码，统一走 i18n。
6. 跨平台差异用 `kIsWeb` / `Platform.isXxx` 判断。
7. 全局提示统一走 `AppToast` / `AppDialog` 服务。
8. 表单字段统一用 `shared/forms` 下的组件，禁止页面里直接写 `TextField` / `DropdownButton`。

## 状态约定

- `code == 0` 表示业务成功；非 0 时 `ErrorInterceptor` 自动 `AppToast.warning(message)`。
- 单请求关 Toast：`Options(extra: {ErrorInterceptor.kShowErrorToast: false})`。
- 单请求开成功 Toast：`Options(extra: {ErrorInterceptor.kShowSuccessToast: true})`。
- 不带鉴权（注册/登录/刷新等）：`Options(extra: {AuthInterceptor.kSkipAuth: true})`。
