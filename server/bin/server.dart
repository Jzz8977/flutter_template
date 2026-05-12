import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

// --------------------------------------------------------------------------
// In-memory state
// --------------------------------------------------------------------------

// 单 demo 用户：所有登录都解析到这一份资料。phone / email / nickname 会被覆盖。
final _demoUser = <String, Object?>{
  'id': 'user_001',
  'email': null,
  'phone': null,
  'nickname': 'Demo User',
  'avatar': 'https://i.pravatar.cc/200?u=demo',
  'bio': 'Hello, this is a demo profile from the local shelf server.',
  'status': 'active',
  'roles': <String>['user'],
  'permissions': <String>[],
  'creditBalance': 1000,
  'createdAt': '2024-01-01T00:00:00.000Z',
  'updatedAt': DateTime.now().toUtc().toIso8601String(),
};

// SMS 验证码内存表：phone -> code。dev 模式直接打到控制台，前端从日志里抄。
final Map<String, String> _smsCodes = {};
final _random = Random();

// --------------------------------------------------------------------------
// Bootstrap
// --------------------------------------------------------------------------

Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final host = Platform.environment['HOST'] ?? '0.0.0.0';

  final router = _buildRouter();
  final handler = const Pipeline()
      .addMiddleware(_logMiddleware)
      .addMiddleware(_corsMiddleware)
      .addMiddleware(_authMiddleware)
      .addMiddleware(_envelopeMiddleware)
      .addHandler(router.call);

  final server = await io.serve(handler, host, port);
  print('Backend ready  →  http://${server.address.host}:${server.port}');
  print('  API prefix: /api  (匹配 one/NestJS 风格)');
  print('  ws://localhost:$port/ws');
  print('');
  print('快速验证：');
  print('  curl -s -X POST http://localhost:$port/api/auth/sms/send \\');
  print('       -H \'Content-Type: application/json\' -d \'{"phone":"13800138000"}\'');
}

// --------------------------------------------------------------------------
// Router
// --------------------------------------------------------------------------

Router _buildRouter() {
  final router = Router();

  // ----- Health（不走 /api 前缀，对齐 one 的 exclude） -----
  router.get('/health', (Request req) => Response.ok('OK'));

  // ----- Auth -----

  // 发送短信验证码：dev 模式直接打到控制台
  router.post('/api/auth/sms/send', (Request req) async {
    final body = await _readJson(req);
    final phone = body['phone'] as String? ?? '';
    if (!_isValidPhone(phone)) {
      throw HttpError(400, '手机号格式不正确');
    }
    final code = (_random.nextInt(900000) + 100000).toString();
    _smsCodes[phone] = code;
    stdout.writeln('[SMS dev] phone=$phone code=$code');
    return _jsonOk({'ok': true, 'ttl': 300});
  });

  // 短信登录：验证码命中则发证；找不到 demoUser 就把这个手机号绑上 demoUser
  router.post('/api/auth/sms/login', (Request req) async {
    final body = await _readJson(req);
    final phone = body['phone'] as String? ?? '';
    final code = body['code'] as String? ?? '';
    if (!_isValidPhone(phone)) throw HttpError(400, '手机号格式不正确');

    final saved = _smsCodes[phone];
    if (saved == null) throw HttpError(400, '请先获取验证码');
    if (saved != code) throw HttpError(400, '验证码错误');
    _smsCodes.remove(phone);

    _demoUser['phone'] = phone;
    _demoUser['nickname'] ??= '用户_${phone.substring(phone.length - 4)}';
    _demoUser['updatedAt'] = DateTime.now().toUtc().toIso8601String();
    return _jsonOk(_issueTokens(phone));
  });

  router.post('/api/auth/refresh', (Request req) async {
    final body = await _readJson(req);
    final rt = body['refreshToken'] as String?;
    if (rt == null || rt.isEmpty) throw HttpError(400, 'Missing refreshToken');
    return _jsonOk(_issueTokens('refreshed'));
  });

  router.post('/api/auth/logout', (Request req) async {
    // 接受任意 body，统一 200
    await _readJson(req);
    return _jsonOk(null);
  });

  router.post('/api/auth/change-password', (Request req) async {
    final body = await _readJson(req);
    final oldPwd = body['oldPassword'] as String?;
    final newPwd = body['newPassword'] as String?;
    if (oldPwd == null || newPwd == null) {
      throw HttpError(400, 'Missing password fields');
    }
    return _jsonOk(null);
  });

  // ----- Me / Users -----

  router.get('/api/auth/me', (Request req) async {
    return _jsonOk({..._demoUser});
  });

  router.patch('/api/users/me/profile', (Request req) async {
    final body = await _readJson(req);
    for (final k in const ['nickname', 'avatar', 'bio']) {
      if (body[k] != null) _demoUser[k] = body[k];
    }
    _demoUser['updatedAt'] = DateTime.now().toUtc().toIso8601String();
    return _jsonOk({
      'nickname': _demoUser['nickname'],
      'avatar': _demoUser['avatar'],
      'bio': _demoUser['bio'],
      'updatedAt': _demoUser['updatedAt'],
    });
  });

  // ----- Files / Avatar -----

  router.post('/api/files', (Request req) async {
    // 不真存，返回带时间戳的 fake url
    final url =
        'https://files.example.com/${DateTime.now().millisecondsSinceEpoch}';
    return _jsonOk({'url': url});
  });

  // 头像上传：one 没有，本 mock 给一个，避免 Flutter 端直接 501。
  // Flutter 端目前抛 BusinessFailure(501)，要联调时把那行注释掉改成调这个。
  router.post('/api/profile/avatar', (Request req) async {
    final url =
        'https://i.pravatar.cc/200?u=${DateTime.now().millisecondsSinceEpoch}';
    _demoUser['avatar'] = url;
    return _jsonOk({'url': url});
  });

  // ----- WebSocket（聊天回显机器人） -----
  router.get('/ws', webSocketHandler((WebSocketChannel ws, String? _) {
    print('WS client connected');
    ws.stream.listen(
      (raw) {
        try {
          final data = jsonDecode(raw as String) as Map<String, dynamic>;
          final type = data['type'] as String?;
          if (type == 'ping') return;
          if (type == 'message') {
            Timer(const Duration(milliseconds: 300), () {
              ws.sink.add(jsonEncode({
                'type': 'message',
                'id': 'srv_${DateTime.now().microsecondsSinceEpoch}',
                'room_id': data['room_id'],
                'sender_id': 'bot',
                'content': 'Echo: ${data['content']}',
                'sent_at': DateTime.now().toUtc().toIso8601String(),
              }));
            });
          }
        } catch (e) {
          print('WS bad payload: $e');
        }
      },
      onDone: () => print('WS client disconnected'),
      onError: (e) => print('WS error: $e'),
    );
  }));

  return router;
}

// --------------------------------------------------------------------------
// Middlewares
// --------------------------------------------------------------------------

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods':
      'GET, POST, PUT, PATCH, DELETE, OPTIONS',
  'Access-Control-Allow-Headers':
      'Origin, Content-Type, Accept, Authorization, X-Requested-With',
  'Access-Control-Max-Age': '3600',
};

Handler _corsMiddleware(Handler inner) {
  return (Request req) async {
    if (req.method == 'OPTIONS') {
      return Response.ok('', headers: _corsHeaders);
    }
    final resp = await inner(req);
    return resp.change(headers: {...resp.headers, ..._corsHeaders});
  };
}

Handler _logMiddleware(Handler inner) {
  return (Request req) async {
    final sw = Stopwatch()..start();
    final resp = await inner(req);
    sw.stop();
    print('${req.method.padRight(6)} /${req.url}  '
        '→ ${resp.statusCode}  (${sw.elapsedMilliseconds}ms)');
    return resp;
  };
}

const _publicPaths = {
  'api/auth/sms/send',
  'api/auth/sms/login',
  'api/auth/refresh',
};

Handler _authMiddleware(Handler inner) {
  return (Request req) async {
    final path = req.url.path; // 'api/auth/sms/send'（no leading slash）
    if (path == 'ws' ||
        path == 'health' ||
        _publicPaths.contains(path) ||
        req.method == 'OPTIONS') {
      return inner(req);
    }
    final auth = req.headers['authorization'] ?? '';
    if (!auth.startsWith('Bearer ')) {
      return Response(
        401,
        body: jsonEncode({'code': 401, 'message': 'Unauthorized', 'content': null}),
        headers: {'content-type': 'application/json'},
      );
    }
    return inner(req);
  };
}

/// 把 router 内部的 `_jsonOk(...)` / 抛出的 HttpError 统一包成 {code, message, content}。
/// WS 路由会用 hijack，无 body 直接返回；这里只动正常 HTTP 响应。
Handler _envelopeMiddleware(Handler inner) {
  return (Request req) async {
    try {
      final resp = await inner(req);
      // health / ws / 已经包过的，原样放行
      if (resp.statusCode == 101 || resp.headers['x-raw'] == '1') return resp;
      return resp;
    } on HttpError catch (e) {
      return Response(
        e.status,
        body: jsonEncode({'code': e.status, 'message': e.message, 'content': null}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    } catch (e, st) {
      print('Unhandled: $e\n$st');
      return Response(
        500,
        body: jsonEncode(
            {'code': 500, 'message': 'Internal error', 'content': null}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
  };
}

// --------------------------------------------------------------------------
// Helpers
// --------------------------------------------------------------------------

class HttpError implements Exception {
  HttpError(this.status, this.message);
  final int status;
  final String message;
}

bool _isValidPhone(String s) => RegExp(r'^1[3-9]\d{9}$').hasMatch(s);

Map<String, Object?> _issueTokens(String tag) {
  final ts = DateTime.now().millisecondsSinceEpoch;
  return {
    'accessToken': 'access_${tag}_$ts',
    'refreshToken': 'refresh_${tag}_$ts',
    'expiresIn': 900,
  };
}

Future<Map<String, dynamic>> _readJson(Request req) async {
  final body = await req.readAsString();
  if (body.isEmpty) return {};
  try {
    final parsed = jsonDecode(body);
    if (parsed is Map<String, dynamic>) return parsed;
  } catch (_) {}
  return {};
}

Response _jsonOk(Object? content) {
  return Response.ok(
    jsonEncode({'code': 200, 'message': 'success', 'content': content}),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}
