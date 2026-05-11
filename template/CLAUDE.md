
---

## 完整版 `CLAUDE.md` v3（直接覆盖）

````markdown
# Flutter 通用模板项目开发指引

## 项目目标
打造一套 Android / iOS / Web 三端通用的 Flutter 起手模板，内置常用功能模块，方便后续新项目快速复用。

## 技术栈
- **状态管理**：Riverpod（`@riverpod` 代码生成）
- **不可变模型**：Freezed + json_serializable
- **路由**：go_router 14.x（声明式 + Shell 路由 + 守卫）
- **网络**：Dio + 拦截器（鉴权 / 日志 / 缓存 / 错误 / 全局提示）
- **本地存储**：flutter_secure_storage（Token）+ shared_preferences（设置）
- **国际化**：flutter_localizations + intl（默认中文，备选英文）
- **日志**：talker_flutter
- **环境管理**：flutter_dotenv

## 平台支持
- ✅ Android、iOS、Web
- ❌ **不要**写桌面端代码

## 依赖说明
没有装 `riverpod_lint` 和 `custom_lint`（避免版本冲突）。代码规范靠遵守约定。

## 目录结构约定

```
lib/
├── main_dev.dart
├── main_prod.dart
├── app/
│   ├── app.dart
│   ├── router/                # go_router 配置 + 路由守卫 + 路由常量
│   └── theme/
├── core/
│   ├── config/                # 环境变量
│   ├── network/               # Dio + 拦截器
│   ├── storage/
│   ├── notification/
│   ├── logger/
│   ├── error/
│   ├── ui/                    # 全局 UI 服务：Toast / Dialog / Loading
│   └── utils/
├── features/
│   ├── auth/                  # 登录 / 注册 / 忘记密码
│   ├── home/                  # 首页（含 Tab 容器）
│   ├── profile/               # ★ 个人中心：信息展示 / 编辑 / 头像
│   ├── chat/
│   ├── file_manager/
│   ├── camera/
│   ├── pdf_viewer/
│   ├── model_viewer/
│   ├── settings/
│   └── showcase/              # ★ 组件演示页（表单 / Toast / Dialog 等）
├── shared/
│   ├── widgets/               # 通用业务组件（空状态、错误重试等）
│   └── forms/                 # ★ 通用表单组件库
└── l10n/
```

## 代码规范
1. 所有 model 用 Freezed。
2. 所有 Provider 用 `@riverpod` 注解。
3. 异步状态用 `AsyncNotifier` + `AsyncValue.when()`。
4. 网络层不在页面直接调 Dio，必须走 Repository。
5. 文案禁止硬编码，统一走 i18n。
6. 跨平台差异用 `kIsWeb` / `Platform.isXxx` 判断。
7. 全局提示统一走 `AppToast` / `AppDialog` 服务。
8. **表单字段统一用 `shared/forms` 下的组件**，禁止页面里直接写 `TextField` / `DropdownButton`。

---

## 开发任务清单（严格按顺序执行）

### Phase 1：基础设施
- [ ] **T1.1** 环境变量与 Flavor
  - `.env.dev` / `.env.prod` / `.env.example`，含 `API_BASE_URL`、`WS_URL`
  - `lib/core/config/env.dart` 暴露环境
  - `main_dev.dart` / `main_prod.dart` 分别加载
  - `pubspec.yaml` 的 `assets:` 加上 `.env.*`
  - `.gitignore` 加 `.env.dev` 和 `.env.prod`，保留 `.env.example`

- [ ] **T1.2** 主题
  - Material 3 明暗双主题
  - 统一定义：主色、success、error、warning、info 五种语义色
  - 主题模式持久化 + Riverpod 暴露

- [ ] **T1.3** 国际化
  - `l10n.yaml` + `app_zh.arb`（默认）+ `app_en.arb`
  - **预置文案**：通用按钮（确定/取消/重试/保存/编辑/删除/退出登录）、错误提示、表单校验提示（必填、格式错误、长度限制）、提示标题（成功/失败/警告/信息）

- [ ] **T1.4** 日志
  - `lib/core/logger/app_logger.dart` 封装 talker
  - 全局 ErrorWidget + PlatformDispatcher.onError 接入

- [ ] **T1.5** 本地存储
  - `SecureStorageService`（Token、用户敏感信息）
  - `PrefsService`（主题、语言、引导页标志）

---

### Phase 2：全局 UI 服务

- [ ] **T2.1** 全局 NavigatorKey + ScaffoldMessengerKey
  - `lib/core/ui/global_keys.dart`
  - 挂在 `MaterialApp.router` 上，让全局提示能脱离 BuildContext

- [ ] **T2.2** `AppToast`
  - `success / error / warning / info` 四个方法
  - 自定义 SnackBar，配主题语义色 + 图标
  - 默认 2 秒，支持自定义时长与位置
  - 多 Toast 排队

- [ ] **T2.3** `AppDialog`
  - `alert / confirm / success / error / warning / info / custom`
  - `isDangerous: true` 时确认按钮显示红色
  - 圆角 16、统一图标 + 标题 + 内容 + 按钮区

- [ ] **T2.4** `AppLoading`
  - `show / hide / runWithLoading<T>`
  - OverlayEntry 实现，计数器机制防并发误关

---

### Phase 3：网络层 + 拦截器联动

- [ ] **T3.1** Dio 实例（拦截器顺序：Auth → Cache → Logger → Error）
- [ ] **T3.2** `ApiResponse<T>` + `Failure` sealed class
- [ ] **T3.3** AuthInterceptor（401 自动刷新 + 失败跳登录）
- [ ] **T3.4** ErrorInterceptor + 全局提示策略
  - 网络错误 → `AppToast.error`
  - 5xx → `AppToast.error`
  - 业务错误（200 但 code != 0） → `AppToast.warning(message)`
  - `RequestOptions.extra` 开关：`showErrorToast`（默认 true）、`showSuccessToast`（默认 false）
- [ ] **T3.5** `BaseRepository` 基类

---

### Phase 4：路由 + 鉴权 + 个人中心

#### 路由树设计

```
/splash                          # 启动页（检查登录态）
/login                           # 登录
/register                        # 注册
/forgot-password                 # 忘记密码

/ (ShellRoute - 带底部导航栏)
  ├─ /home                       # 首页
  ├─ /chat                       # 聊天列表
  ├─ /files                      # 文件
  └─ /profile                    # 个人中心（Tab）
      ├─ /profile/edit           # 编辑资料
      ├─ /profile/avatar         # 头像裁剪/上传
      ├─ /profile/change-password
      └─ /profile/about          # 关于

/settings                        # 设置（非 Tab，从个人中心跳）
/showcase                        # ★ 组件演示入口（从设置进，方便调试）
  ├─ /showcase/forms             # 表单组件演示
  ├─ /showcase/toast             # Toast 演示
  ├─ /showcase/dialog            # Dialog 演示
  └─ /showcase/loading           # Loading 演示

/pdf-viewer?url=...              # PDF 查看
/model-viewer?src=...            # 3D 模型查看
/camera                          # 相机拍摄
```

- [ ] **T4.1** go_router 配置
  - `lib/app/router/app_router.dart` + `route_names.dart`（路由名常量）
  - 顶层 ShellRoute 带底部导航栏（Home / Chat / Files / Profile）
  - 路由守卫：未登录跳 `/login`；已登录访问 `/login` 跳 `/home`
  - 使用全局 NavigatorKey
  - 用 `path` + `name` 双向跳转：跳转优先用 `context.goNamed(RouteNames.profile)`
  - 错误页（404）

- [ ] **T4.2** 鉴权模块
  - `AuthRepository`：login / register / logout / refreshToken / currentUser / changePassword
  - `AuthNotifier`（AsyncNotifier）：登录态管理
  - Token 持久化、应用启动自动恢复
  - 登录页 / 注册页 / 忘记密码页

- [ ] **T4.3** ★ 个人中心模块 `features/profile/`
  - **User 模型**（Freezed）：
    ```
    id, username, nickname, avatar, email, phone, gender, birthday,
    bio, createdAt, lastLoginAt
    ```
  - **UserRepository**：`getProfile()` / `updateProfile()` / `uploadAvatar()` / `changePassword()`
  - **`profileProvider`**（AsyncNotifier）：拉取当前用户信息、刷新、本地缓存
  - **页面**：
    1. **ProfilePage**（Tab 入口）
       - 顶部：头像（点击进头像页）+ 昵称 + 简介
       - 信息行：邮箱 / 手机 / 性别 / 生日 / 注册时间
       - 操作区：编辑资料 / 修改密码 / 设置 / 退出登录
       - 退出登录用 `AppDialog.confirm(isDangerous: true)`
       - 数据用 `AsyncValue.when` 渲染（loading 用骨架屏，error 用 ErrorRetryWidget）
    2. **ProfileEditPage** — 用通用表单组件改资料（昵称、性别、生日、简介），保存调 `updateProfile`
    3. **AvatarPage** — image_picker 选图 → 上传 → 刷新 profileProvider
    4. **ChangePasswordPage** — 旧密码 + 新密码 + 确认新密码
    5. **AboutPage** — 应用版本、技术栈、版权

---

### Phase 5：★ 通用表单组件库 + 演示页

> 这一步**必须**完成，因为后续个人中心、设置、聊天输入框都要用。

- [ ] **T5.1** 表单基础
  - `lib/shared/forms/form_state.dart`：`FormFieldStatus`（idle / focused / error / disabled）
  - 统一规范：所有表单组件接收 `value`、`onChanged`、`label`、`hint`、`errorText`、`enabled`、`required` 这些通用属性

- [ ] **T5.2** 文本类输入组件 `lib/shared/forms/text_fields/`
  - `AppTextField` — 单行文本（基础款，所有文本类共享样式）
  - `AppTextArea` — 多行文本，自动撑高，字数计数
  - `AppPasswordField` — 密码，右侧眼睛切换可见
  - `AppSearchField` — 搜索，左侧搜索图标 + 右侧清空
  - `AppEmailField` — 内置邮箱格式校验
  - `AppPhoneField` — 内置手机号校验（默认中国大陆，可配置国家码）
  - `AppNumberField` — 数字输入，支持整数/小数/最大最小值
  - `AppCodeField` — 验证码输入（4-6 位独立格子）

- [ ] **T5.3** 选择类组件 `lib/shared/forms/selectors/`
  - `AppDropdown<T>` — 下拉单选
  - `AppMultiSelect<T>` — 下拉多选（弹底部表单或弹窗）
  - `AppRadioGroup<T>` — 单选组（横/竖排）
  - `AppCheckboxGroup<T>` — 多选组
  - `AppSwitch` — 开关
  - `AppSegmentedControl<T>` — 分段选择器（iOS 风格）
  - `AppChipSelect<T>` — 标签选择（单选/多选）

- [ ] **T5.4** 时间日期组件 `lib/shared/forms/date_time/`
  - `AppDatePicker` — 日期选择（支持范围限制）
  - `AppTimePicker` — 时间选择
  - `AppDateTimePicker` — 日期 + 时间
  - `AppDateRangePicker` — 日期区间
  - 移动端：底部弹滚轮；Web 端：弹窗日历

- [ ] **T5.5** 高级组件 `lib/shared/forms/advanced/`
  - `AppSlider` — 滑块（单值 + 范围）
  - `AppRating` — 星级评分
  - `AppFileUploadField` — 文件上传（带预览缩略图、进度、删除按钮）
  - `AppImageUploadField` — 图片上传（单图 / 多图九宫格）
  - `AppColorPicker` — 颜色选择
  - `AppLocationField` — 位置选择（先做占位，调用方传 picker）

- [ ] **T5.6** 表单容器 `lib/shared/forms/`
  - `AppForm` — 包一层 `Form`，统一字段间距与提交逻辑
  - `AppFormSection` — 分组（带标题 + 描述）
  - `AppFormItem` — 单行字段容器（label 左侧 + 内容右侧 或上下排列两种模式）
  - 提供 `AppFormController`：统一 validate / reset / submit

- [ ] **T5.7** 演示页 `features/showcase/`
  - **FormShowcasePage** — 把上面所有表单组件分组展示，每个组件给一个 demo + 当前值实时回显
  - **ToastShowcasePage** — 四种 Toast 按钮触发
  - **DialogShowcasePage** — 各种 Dialog 触发 + 返回值显示
  - **LoadingShowcasePage** — Loading 触发 + `runWithLoading` 模拟请求
  - **ShowcaseHomePage** — 演示入口，列表跳转上述四页

---

### Phase 6：核心功能模块（独立可挑顺序）
- [ ] **T6.1** 文件上传（带进度）
- [ ] **T6.2** 文件保存 / 导出 / 系统文件（Web 用 Blob 下载）
- [ ] **T6.3** `AppImage` 封装 cached_network_image
- [ ] **T6.4** 相机 + 图片库（Web 仅图库，权限被拒引导跳设置）
- [ ] **T6.5** PDF 加载（Syncfusion，社区版有水印需提示）
- [ ] **T6.6** 3D 模型加载（model_viewer_plus）
- [ ] **T6.7** 推送（FCM，Firebase 配置先用占位 + README 指引）

---

### Phase 7：聊天功能
- [ ] **T7.1** WebSocket 管理（重连 / 心跳 / 状态提示用 Toast）
- [ ] **T7.2** 聊天 UI（消息列表反向滚动 + 分页 + 气泡）
- [ ] **T7.3** 聊天状态管理（先做内存版，预留持久化接口）

---

### Phase 8：设置页 + 收尾
- [ ] **T8.1** 设置页（主题 / 语言 / 清缓存 / 演示入口 / 关于）
- [ ] **T8.2** 通用业务组件（空状态、错误重试、骨架屏、列表分页）
- [ ] **T8.3** README（平台支持矩阵、模块用法示例、Firebase 指引、命令清单）

---

## 平台差异处理清单
| 功能 | Web 适配 |
|---|---|
| 相机 | 仅图库 |
| 文件保存 | Blob + anchor.download |
| 推送 | Firebase Web Push（需 service worker） |
| Secure Storage | 自动降级到 IndexedDB |
| 3D 模型 | model_viewer_plus Web 表现最佳 |
| PDF | Syncfusion Web 模式 |
| 日期选择 | 弹窗日历（避免移动端滚轮） |

## 命令速查
```bash
flutter run -t lib/main_dev.dart -d chrome
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch --delete-conflicting-outputs
flutter gen-l10n
flutter analyze
flutter build apk --release -t lib/main_prod.dart
flutter build ipa --release -t lib/main_prod.dart
flutter build web --release -t lib/main_prod.dart
```

## 开发节奏
严格按 Phase 顺序。每 Phase 完成后：
1. `flutter analyze` 零警告
2. `flutter run -d chrome` 启动验证
3. 汇报：实现的文件清单 + 关键设计点 + 遗留 TODO
4. 等用户确认再进下一阶段

## 关键 API 使用示例

```dart
// === 路由跳转 ===
context.goNamed(RouteNames.profile);
context.pushNamed(RouteNames.profileEdit);
context.pushNamed(RouteNames.pdfViewer, queryParameters: {'url': fileUrl});

// === 全局提示 ===
AppToast.success('保存成功');
AppToast.error('网络错误');
final ok = await AppDialog.confirm(
  title: '退出登录',
  message: '确定要退出当前账号吗？',
  isDangerous: true,
);

// === 全局 Loading ===
final user = await AppLoading.runWithLoading(
  () => ref.read(authRepoProvider).login(name, pwd),
  message: '登录中…',
);

// === 表单 ===
AppForm(
  controller: _formCtrl,
  children: [
    AppFormSection(
      title: '基本信息',
      children: [
        AppTextField(label: '昵称', value: nickname, onChanged: ..., required: true),
        AppEmailField(label: '邮箱', value: email, onChanged: ...),
        AppDropdown<Gender>(
          label: '性别',
          value: gender,
          items: Gender.values,
          itemLabel: (g) => g.label,
          onChanged: ...,
        ),
        AppDatePicker(label: '生日', value: birthday, onChanged: ...),
        AppTextArea(label: '简介', value: bio, onChanged: ..., maxLength: 200),
      ],
    ),
  ],
);

// === 个人中心数据用法 ===
final profileAsync = ref.watch(profileProvider);
profileAsync.when(
  loading: () => const ProfileSkeleton(),
  error: (e, _) => ErrorRetryWidget(onRetry: () => ref.invalidate(profileProvider)),
  data: (user) => ProfileContent(user: user),
);

// === 网络请求控制提示 ===
dio.post('/profile', data: {...}, options: Options(extra: {
  'showSuccessToast': true,
  'showErrorToast': false,  // 业务自己处理
}));
```
````

---