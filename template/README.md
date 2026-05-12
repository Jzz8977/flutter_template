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
flutter run -t lib/main_dev.dart -d chrome --web-port 5175   # Web（端口固定，方便 CORS 白名单）
flutter run -t lib/main_dev.dart                              # 自动选设备
```

> **Web 端必须用固定端口 `--web-port`**。Flutter web 默认随机端口，每次启动都变，后端 CORS 白名单跟不上。IntelliJ / VS Code 的 run 配置里也加上 `--web-port=5175`。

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

## 新增一个页面 / 功能：完整流程

下面以「**新增一个 Task 模块（列表 + 详情 + 新建）**」为例，把所有要碰的文件按顺序走一遍。新功能照着抄就行。

### Step 1 — 加路由常量

`lib/app/router/route_names.dart`：

```dart
class RouteNames {
  // ...existing...
  static const tasks = 'tasks';
  static const taskDetail = 'task-detail';
  static const taskCreate = 'task-create';
}

class RoutePaths {
  // ...existing...
  static const tasks = '/tasks';
  static const taskDetail = ':taskId';      // 子路由用相对路径
  static const taskCreate = 'new';
}
```

### Step 2 — 注册路由

`lib/app/router/app_router.dart`：

- **要进 Tab Shell**（带底部导航）：放进 `StatefulShellRoute` 的某个 `StatefulShellBranch`，参照 chat / profile
- **不带底部导航**（全屏页 / 模态）：放在顶层 `routes:` 里，参照 `RoutePaths.pdfViewer`
- **未登录可访问**：把 path 加进 `_publicRoutes`

示例（顶层）：

```dart
GoRoute(
  path: RoutePaths.tasks,
  name: RouteNames.tasks,
  builder: (_, _) => const TaskListPage(),
  routes: [
    GoRoute(
      path: RoutePaths.taskCreate,
      name: RouteNames.taskCreate,
      builder: (_, _) => const TaskCreatePage(),
    ),
    GoRoute(
      path: RoutePaths.taskDetail,
      name: RouteNames.taskDetail,
      builder: (_, state) => TaskDetailPage(
        taskId: state.pathParameters['taskId']!,
      ),
    ),
  ],
),
```

### Step 3 — 写 Model（Freezed）

`lib/features/task/data/task_model.dart`：

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

@freezed
abstract class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    String? description,
    @Default(false) bool done,
    DateTime? dueAt,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
```

枚举用 `@JsonValue`：

```dart
enum TaskStatus {
  @JsonValue('todo') todo,
  @JsonValue('done') done,
}
```

### Step 4 — 写 Repository

`lib/features/task/data/task_repository.dart`：

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/base_repository.dart';
import '../../../core/network/dio_client.dart' show dioProvider;
import 'task_model.dart';

part 'task_repository.g.dart';

class TaskRepository extends BaseRepository {
  const TaskRepository(super.dio);

  Future<List<Task>> list({int page = 1, int size = 20}) {
    return request<List<Task>>(
      call: () => dio.get<dynamic>('/tasks', queryParameters: {
        'page': page,
        'size': size,
      }),
      fromData: (json) => (json as List)
          .cast<Map<String, dynamic>>()
          .map(Task.fromJson)
          .toList(),
    );
  }

  Future<Task> detail(String id) => request<Task>(
    call: () => dio.get<dynamic>('/tasks/$id'),
    fromData: (json) => Task.fromJson(json as Map<String, dynamic>),
  );

  Future<Task> create({required String title, String? description}) {
    return request<Task>(
      call: () => dio.post<dynamic>('/tasks', data: {
        'title': title,
        'description': ?description,
      }),
      fromData: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }
}

@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) =>
    TaskRepository(ref.watch(dioProvider));
```

**关键约定**：

- 必须继承 `BaseRepository`，**不**在页面里直接调 `dio`
- 列表返回用 `request<List<X>>` + `(json as List).map(X.fromJson)`
- 单对象用 `request<X>` + `X.fromJson(json as Map<String, dynamic>)`
- 可选 body 字段用 Dart 3 的 `?value` 语法，null 时自动去掉
- 想关 / 开全局提示：`Options(extra: {ErrorInterceptor.kShowErrorToast: false, ErrorInterceptor.kShowSuccessToast: true})`

### Step 5 — 写 Notifier（AsyncNotifier）

`lib/features/task/state/task_list_notifier.dart`：

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/task_model.dart';
import '../data/task_repository.dart';

part 'task_list_notifier.g.dart';

@riverpod
class TaskListNotifier extends _$TaskListNotifier {
  @override
  Future<List<Task>> build() {
    return ref.watch(taskRepositoryProvider).list();
  }

  Future<void> add({required String title, String? description}) async {
    final repo = ref.read(taskRepositoryProvider);
    final created = await repo.create(title: title, description: description);
    // 乐观插入：避免再请求一次列表
    final cur = state.asData?.value ?? const <Task>[];
    state = AsyncData([created, ...cur]);
  }

  void refresh() => ref.invalidateSelf();
}
```

**注意 Provider 命名**：`@Riverpod` 注解的 class 后缀 `Notifier` 会被生成器**剥掉**——`TaskListNotifier` 生成的是 `taskListProvider`，不是 `taskListNotifierProvider`。带参数的家族用 `@riverpod` + 普通函数 / 带参 class，参考 `lib/features/chat/state/chat_room_notifier.dart`。

### Step 6 — 写页面

`lib/features/task/presentation/task_list_page.dart`：

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_retry_widget.dart';
import '../../../shared/widgets/skeleton.dart';
import '../state/task_list_notifier.dart';

class TaskListPage extends ConsumerWidget {
  const TaskListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(taskListProvider);   // ← 注意是 taskListProvider

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tasksTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.pushNamed(RouteNames.taskCreate),
        child: const Icon(Icons.add),
      ),
      body: tasks.when(
        loading: () => const ListSkeleton(itemCount: 8),
        error: (e, _) => ErrorRetryWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(taskListProvider),
        ),
        data: (list) => list.isEmpty
            ? const EmptyState(message: '暂无任务')
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(taskListProvider),
                child: ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final t = list[i];
                    return ListTile(
                      title: Text(t.title),
                      subtitle: t.description == null ? null : Text(t.description!),
                      onTap: () => context.pushNamed(
                        RouteNames.taskDetail,
                        pathParameters: {'taskId': t.id},
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
```

### Step 7 — 补 i18n

`lib/l10n/app_zh.arb` / `app_en.arb` 同步加 `tasksTitle` 之类的 key（**不要**写硬编码字符串）。

### Step 8 — 跑 codegen / i18n / analyze

```bash
# 写完 model / Provider 必跑（任选其一）
dart run build_runner build                              # 跑一次
dart run build_runner watch                              # 监听文件改动，开发期常驻这个
dart run build_runner build --delete-conflicting-outputs # 撞产物冲突时加这个

flutter gen-l10n                                          # 改了 .arb 才需要
flutter analyze                                           # 必须 0 警告
```

**什么改动需要跑 `build_runner`**：

| 改了 | 要跑吗 |
|---|---|
| `@freezed` class 加字段 / 新建 model | ✅ |
| `@riverpod` / `@Riverpod` 注解的 Provider / Notifier | ✅ |
| `@JsonSerializable` / `fromJson` / `toJson` | ✅ |
| 普通函数体、Repository 方法、页面 UI、Widget 重排 | ❌ |
| `.arb` 文案 | ❌（改跑 `flutter gen-l10n`） |
| 路由表、`route_names.dart` 常量 | ❌ |

判断方法：文件顶部看到 `part 'xxx.freezed.dart';` 或 `part 'xxx.g.dart';` —— 改了**生成产物的来源（class/字段/注解）**就要跑；只改方法体不用。

> 改完 codegen 还红 → 跑了但 IDE 没刷新 → Dart: Restart Analysis Server / 重启 IDE。

---

## 页面数据流——三种典型形态

| 形态 | 用法 | 例子 |
|---|---|---|
| **一次性读** | `Future<T>` + `FutureBuilder` ❌——**别用** | — |
| **可刷新读** | `@riverpod Future<T> xxx(Ref ref) => repo.fetch();` + `ref.watch(...)` + `ref.invalidate(...)` | `profileProvider` |
| **可读 + 可改 + 缓存** | `@riverpod class XxxNotifier extends _$XxxNotifier { Future<T> build(); Future<void> update(...) }` | `authNotifier` / `profileNotifier` |
| **带参数（家族）** | `@riverpod` + 函数 / class 参数 | `chatRoomProvider(roomId: 'x')` |

页面消费固定三连：

```dart
asyncX.when(
  loading: () => const ListSkeleton(itemCount: 8),     // 或自定义骨架
  error: (e, _) => ErrorRetryWidget(
    message: e.toString(),
    onRetry: () => ref.invalidate(xxxProvider),
  ),
  data: (value) => YourContent(value),
);
```

写动作时**只**通过 Notifier 暴露的方法，禁止页面直接读 Repository 改服务端再 invalidate Provider——会绕开 Notifier 的状态管理。

---

## 组件引用速查

> 同一类需求一定先看下面这份表，**不要**自己写 `TextField` / `showDialog` / `CircularProgressIndicator` / `SnackBar`。

### 全局服务（脱离 BuildContext 也能调）

| 用途 | API | 引入 |
|---|---|---|
| Toast | `AppToast.success / error / warning / info` | `core/ui/app_toast.dart` |
| 弹窗 | `AppDialog.alert / confirm / success / error / warning / info / custom` | `core/ui/app_dialog.dart` |
| 全屏 Loading | `AppLoading.show / hide / runWithLoading<T>` | `core/ui/app_loading.dart` |
| 跳转 | `context.goNamed / pushNamed` + `RouteNames` | `app/router/route_names.dart` |

### 表单（**所有**输入控件都从这里引）

```dart
import 'package:template/shared/forms/forms.dart';
```

| 类型 | 组件 |
|---|---|
| 文本 | `AppTextField` / `AppTextArea` / `AppPasswordField` / `AppSearchField` / `AppEmailField` / `AppPhoneField` / `AppNumberField` / `AppCodeField` |
| 选择 | `AppDropdown<T>` / `AppMultiSelect<T>` / `AppRadioGroup<T>` / `AppCheckboxGroup<T>` / `AppSwitch` / `AppSegmentedControl<T>` / `AppChipSelect<T>` |
| 日期 | `AppDatePicker` / `AppTimePicker` / `AppDateTimePicker` / `AppDateRangePicker` |
| 高级 | `AppSlider` / `AppRangeSlider` / `AppRating` / `AppFileUploadField` / `AppImageUploadField` / `AppColorPicker` / `AppLocationField` |
| 容器 | `AppForm` / `AppFormSection` / `AppFormItem` / `AppFormController` |

所有组件都接受 `value` / `onChanged` / `label` / `hint` / `errorText` / `enabled` / `required`，校验通过 `validator` 回调。组件演示见 `/showcase/forms`。

### 业务组件

```dart
import 'package:template/shared/widgets/empty_state.dart';
import 'package:template/shared/widgets/error_retry_widget.dart';
import 'package:template/shared/widgets/skeleton.dart';
import 'package:template/shared/widgets/paged_list_view.dart';
import 'package:template/shared/widgets/app_image.dart';
```

| 场景 | 组件 |
|---|---|
| 空列表 | `EmptyState(message, subtitle?)` |
| 加载占位 | `Skeleton(width, height)` / `ListSkeleton(itemCount)` |
| 加载失败 | `ErrorRetryWidget(message, onRetry)` |
| 分页列表 | `PagedListView<T>(loader: (page,size) => ..., itemBuilder: ...)` |
| 网络图片 | `AppImage(url)`（自动处理本地路径 / 占位 / 失败兜底） |

### 网络 / 文件 / 媒体

| 用途 | Provider / 类 | 路径 |
|---|---|---|
| Dio 实例 | `dioProvider` | `core/network/dio_client.dart` |
| 写 Repository | 继承 `BaseRepository` | `core/network/base_repository.dart` |
| 文件上传 | `uploadServiceProvider` → `uploadFile / uploadBytes` | `core/network/upload_service.dart` |
| WebSocket | `webSocketServiceProvider` + `webSocketStateControllerProvider` | `core/network/websocket_service.dart` |
| 文件下载 / 保存 / 分享 | `fileServiceProvider` | `core/file/file_service.dart` |
| 拍照 / 选图 | `mediaPickerServiceProvider` | `core/media/media_picker_service.dart` |
| 权限 | `permissionServiceProvider` | `core/permission/permission_service.dart` |
| 清缓存 | `cacheServiceProvider` | `core/cache/cache_service.dart` |

### 存储

```dart
final prefs   = ref.read(prefsServiceProvider);          // SharedPreferences
final secure  = ref.read(secureStorageServiceProvider);  // 加密存储（token 等）
```

### 日志

```dart
import 'package:template/core/logger/app_logger.dart';

appLogger.debug('foo');
appLogger.error('bad', e, st);
```

---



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

## 后端约定

模板默认对接 NestJS 风格的统一包裹结构（对齐 [one](https://github.com/jzz/one) 项目）：

```jsonc
// 成功
{ "code": 200, "message": "success", "content": <data> }
// 失败（HTTP 4xx / 5xx）
{ "code": 422, "message": "参数校验失败", "content": { "fieldErrors": ... } }
```

- `code == 200` 业务成功；其他值会被识别为 `BusinessFailure`，`ErrorInterceptor` 自动 `AppToast.warning(message)`
- `content` 字段才是真正的业务数据；`BaseRepository.request` 已经帮你拆好
- 单请求关 Toast：`Options(extra: {ErrorInterceptor.kShowErrorToast: false})`
- 单请求开成功 Toast：`Options(extra: {ErrorInterceptor.kShowSuccessToast: true})`
- 不带鉴权（登录/刷新等）：`Options(extra: {AuthInterceptor.kSkipAuth: true})`

> 如果后端结构不同（例如 `{code:0, data}`），改两个地方就够：`core/network/api_response.dart` 的 `content` 字段名 + `isSuccess` 判定；`core/network/base_repository.dart::requestVoid` 和 `core/network/interceptors/error_interceptor.dart::onResponse` 里的成功码判定。

## 当前登录方式

模板已接入 **手机号 + 短信验证码** 登录（对齐 one 的 `POST /api/auth/sms/send` 和 `POST /api/auth/sms/login`）。流程：

1. 输入手机号 → 点击「获取验证码」（60s 冷却）
2. one 后端在 `SMS_PROVIDER=dev` 时把验证码打到 nest 控制台日志：`[SMS dev] phone=... code=...`
3. 输入验证码 → 登录 / 注册（手机号未注册时后端自动 bootstrap 新用户）

切换其他登录方式：`features/auth/data/auth_repository.dart` + `features/auth/state/auth_notifier.dart` + `features/auth/presentation/login_page.dart`。
