# Demo Backend

最小可用的 Dart shelf 后端，给 `template/` Flutter 工程做联调。

## 启动

```bash
cd server
dart pub get
dart run bin/server.dart
# Backend ready  →  http://0.0.0.0:8080
```

默认端口 8080；可用 `PORT=9000 dart run bin/server.dart` 覆盖。

## 提供的接口

| 方法 | 路径 | 用途 |
|---|---|---|
| POST | `/auth/login` | 任意非空 username/password 都通过，返回 token |
| POST | `/auth/register` | 同上 |
| POST | `/auth/refresh` | 把 refresh token 换成新的 access token |
| POST | `/auth/logout` | 200 |
| POST | `/auth/forgot-password` | 200 |
| GET  | `/profile` | 返回 demo 用户（带 pravatar 头像）|
| PUT  | `/profile` | 部分字段更新内存里的 demo 用户 |
| POST | `/profile/avatar` | 忽略上传内容，返回带时间戳的 pravatar URL |
| POST | `/profile/change-password` | 200 |
| POST | `/files` | 忽略上传，返回伪 URL |
| WS   | `/ws` | 聊天回显机器人：收到 `{type:'message'}` 后 300ms 回一条 bot 消息 |

返回结构统一：`{ "code": 0, "message": "ok", "data": ... }`，与 Flutter 端 `ApiResponse<T>` 对齐。

## 鉴权

除 `/auth/login` `/auth/register` `/auth/refresh` `/auth/forgot-password` `/ws` 外，其他接口必须带 `Authorization: Bearer xxx`。AuthInterceptor 会自动注入登录后拿到的 access token。

> 服务端只检查 header 存在性，不校验签名 —— 仅供前端 demo。

## 客户端配置

`template/.env.dev`（默认值）：

```
API_BASE_URL=http://localhost:8080
WS_URL=ws://localhost:8080/ws
```

### Android 模拟器

Android emulator 里 `localhost` 指模拟器自己，连宿主机要用 `10.0.2.2`：

```
API_BASE_URL=http://10.0.2.2:8080
WS_URL=ws://10.0.2.2:8080/ws
```

同时在 `template/android/app/src/main/AndroidManifest.xml` 的 `<application>` 加：

```xml
android:usesCleartextTraffic="true"
```

### iOS 模拟器

`localhost` 直接可用。如果用 `http://` 还要在 `template/ios/Runner/Info.plist` 加：

```xml
<key>NSAppTransportSecurity</key>
<dict>
  <key>NSAllowsLocalNetworking</key>
  <true/>
</dict>
```

### 真机

把 `localhost` 换成宿主机的局域网 IP（`ipconfig getifaddr en0` 拿 Mac 的 IP），手机与电脑同一 WiFi。

## 快速验证

```bash
# 登录
curl -s http://localhost:8080/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"username":"demo","password":"demo"}' | jq

# 拿 profile
TOKEN=$(curl -s http://localhost:8080/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"username":"demo","password":"demo"}' \
  | jq -r '.data.access_token')

curl -s http://localhost:8080/profile -H "Authorization: Bearer $TOKEN" | jq
```
