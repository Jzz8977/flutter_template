# Demo Backend

最小可用的 Dart shelf mock 后端，给 `template/` Flutter 工程做联调。**契约已对齐 one/NestJS 项目**：

- 全局前缀 `/api`（健康检查 `/health` 和 WS `/ws` 除外）
- 统一包裹 `{code: 200, message: 'success', content: <data>}`
- Token 驼峰 `accessToken / refreshToken / expiresIn`
- 登录走手机号 + SMS 验证码

## 启动

```bash
cd server
dart pub get
dart run bin/server.dart
# Backend ready  →  http://0.0.0.0:8080
```

默认端口 8080；可用 `PORT=9000 dart run bin/server.dart` 覆盖。

## 接口

| 方法 | 路径 | 用途 |
|---|---|---|
| GET  | `/health` | 健康检查（不带 /api 前缀） |
| POST | `/api/auth/sms/send` | 发送验证码，**控制台打印** `[SMS dev] phone=... code=...` |
| POST | `/api/auth/sms/login` | phone + code → tokens |
| POST | `/api/auth/refresh` | 用 refreshToken 换新 tokens |
| POST | `/api/auth/logout` | 200 |
| POST | `/api/auth/change-password` | oldPassword + newPassword → 200 |
| GET  | `/api/auth/me` | 当前用户（id/email/phone/nickname/avatar/bio/roles/permissions/creditBalance/...）|
| PATCH| `/api/users/me/profile` | 更新 nickname/avatar/bio |
| POST | `/api/profile/avatar` | mock 头像上传，返回 pravatar 链接（one 没此接口） |
| POST | `/api/files` | mock 文件上传，返回伪 URL |
| WS   | `/ws` | 聊天回显机器人：收到 `{type:'message'}` 后 300ms 回一条 bot 消息 |

## 鉴权

除 `/api/auth/sms/*`、`/api/auth/refresh`、`/health`、`/ws` 外，其他接口必须带 `Authorization: Bearer <token>`。  
服务端只检查 header 存在性，不校验签名。

## 切换 mock / one

`template/.env.dev` 的 `API_BASE_URL` 改一行就行：

```bash
# 用本地 mock（默认）
API_BASE_URL=http://localhost:8080/api
WS_URL=ws://localhost:8080/ws

# 用 one 的 NestJS 后端
API_BASE_URL=http://localhost:4000/api
WS_URL=ws://localhost:4000/ws    # one 暂无 WS，会一直重连
```

改完**必须重启 Flutter**（dotenv 不热加载）。

## 客户端配置

### Android 模拟器

`localhost` 指模拟器自己，连宿主机要用 `10.0.2.2`：

```
API_BASE_URL=http://10.0.2.2:8080/api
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

把 `localhost` 换成宿主机的局域网 IP（`ipconfig getifaddr en0`），手机与电脑同一 WiFi。

## 快速验证

```bash
# 1) 发验证码 —— 看 server 终端会打 [SMS dev] phone=... code=XXXXXX
curl -s -X POST http://localhost:8080/api/auth/sms/send \
  -H 'Content-Type: application/json' \
  -d '{"phone":"13800138000"}' | jq

# 2) 用上一步的 code 登录
curl -s -X POST http://localhost:8080/api/auth/sms/login \
  -H 'Content-Type: application/json' \
  -d '{"phone":"13800138000","code":"<上面终端打出来的 6 位数>"}' | jq

# 3) 拿 token 调 /auth/me
TOKEN=<上一步返回的 accessToken>
curl -s http://localhost:8080/api/auth/me -H "Authorization: Bearer $TOKEN" | jq
```
