import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

// 内存里的"用户"，所有登录账号都解析到同一个 demo 用户。
final _demoUser = <String, Object?>{
  'id': 'user_001',
  'username': 'demo',
  'nickname': 'Demo User',
  'avatar': 'https://i.pravatar.cc/200?u=demo',
  'email': 'demo@example.com',
  'phone': '13800138000',
  'gender': 'male',
  'birthday': '1990-01-01T00:00:00.000Z',
  'bio': 'Hello, this is a demo profile from the local shelf server.',
  'createdAt': '2024-01-01T00:00:00.000Z',
  'lastLoginAt': DateTime.now().toUtc().toIso8601String(),
};

Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final host = Platform.environment['HOST'] ?? '0.0.0.0';

  final router = _buildRouter();
  final handler = const Pipeline()
      .addMiddleware(_logMiddleware)
      .addMiddleware(_corsMiddleware)
      .addMiddleware(_authMiddleware)
      .addHandler(router.call);

  final server = await io.serve(handler, host, port);
  print('Backend ready  →  http://${server.address.host}:${server.port}');
  print('  curl http://localhost:$port/profile -H "Authorization: Bearer demo"');
  print('  ws://localhost:$port/ws');
}

// --------------------------------------------------------------------------
// Router
// --------------------------------------------------------------------------

Router _buildRouter() {
  final router = Router();

  // ----- Auth -----
  router.post('/auth/login', (Request req) async {
    final body = await _readJson(req);
    final username = body['username'] as String? ?? '';
    final password = body['password'] as String? ?? '';
    if (username.isEmpty || password.isEmpty) {
      return _json(_err(1002, 'Missing credentials'));
    }
    // Demo: 任何非空账号密码都通过
    _demoUser['username'] = username;
    return _json(_ok({
      'access_token': 'access_${username}_${DateTime.now().millisecondsSinceEpoch}',
      'refresh_token': 'refresh_${username}_${DateTime.now().millisecondsSinceEpoch}',
    }));
  });

  router.post('/auth/register', (Request req) async {
    final body = await _readJson(req);
    final username = body['username'] as String? ?? 'newuser';
    final email = body['email'] as String?;
    _demoUser['username'] = username;
    if (email != null) _demoUser['email'] = email;
    return _json(_ok({
      'access_token': 'access_$username',
      'refresh_token': 'refresh_$username',
    }));
  });

  router.post('/auth/refresh', (Request req) async {
    final body = await _readJson(req);
    final rt = body['refresh_token'] as String?;
    if (rt == null || rt.isEmpty) return _json(_err(1003, 'Missing refresh token'));
    return _json(_ok({
      'access_token': 'access_refreshed_${DateTime.now().millisecondsSinceEpoch}',
      'refresh_token': rt,
    }));
  });

  router.post('/auth/logout', (Request req) async => _json(_ok(null)));

  router.post('/auth/forgot-password', (Request req) async {
    final body = await _readJson(req);
    final email = body['email'] as String? ?? '';
    if (email.isEmpty) return _json(_err(1004, 'Missing email'));
    return _json(_ok({'sent_to': email}));
  });

  // ----- Profile -----
  router.get('/profile', (Request req) async => _json(_ok({..._demoUser})));

  router.put('/profile', (Request req) async {
    final body = await _readJson(req);
    body.forEach((k, v) {
      if (v != null) _demoUser[k] = v;
    });
    _demoUser['lastLoginAt'] = DateTime.now().toUtc().toIso8601String();
    return _json(_ok({..._demoUser}));
  });

  router.post('/profile/avatar', (Request req) async {
    // 不真实保存文件，直接返回一个伪 URL（带时间戳避免缓存）。
    final url = 'https://i.pravatar.cc/200?u=${DateTime.now().millisecondsSinceEpoch}';
    _demoUser['avatar'] = url;
    return _json(_ok({'url': url}));
  });

  router.post('/profile/change-password', (Request req) async {
    final body = await _readJson(req);
    final oldPwd = body['old_password'] as String?;
    final newPwd = body['new_password'] as String?;
    if (oldPwd == null || newPwd == null) {
      return _json(_err(1005, 'Missing password fields'));
    }
    return _json(_ok(null));
  });

  // ----- Files -----
  router.post('/files', (Request req) async {
    final fakeUrl =
        'https://files.example.com/${DateTime.now().millisecondsSinceEpoch}';
    return _json(_ok({'url': fakeUrl}));
  });

  // ----- WebSocket（聊天回显机器人）-----
  router.get('/ws', webSocketHandler((WebSocketChannel ws, String? _) {
    print('WS client connected');
    ws.stream.listen(
      (raw) {
        try {
          final data = jsonDecode(raw as String) as Map<String, dynamic>;
          final type = data['type'] as String?;
          if (type == 'ping') return; // 心跳忽略
          if (type == 'message') {
            // 300ms 后以 bot 身份回显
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
    final stopwatch = Stopwatch()..start();
    final resp = await inner(req);
    stopwatch.stop();
    print('${req.method.padRight(6)} /${req.url}  '
        '→ ${resp.statusCode}  (${stopwatch.elapsedMilliseconds}ms)');
    return resp;
  };
}

const _publicPaths = {
  'auth/login',
  'auth/register',
  'auth/refresh',
  'auth/forgot-password',
};

Handler _authMiddleware(Handler inner) {
  return (Request req) async {
    final path = req.url.path; // 'auth/login' (no leading slash)
    if (path == 'ws' || _publicPaths.contains(path) || req.method == 'OPTIONS') {
      return inner(req);
    }
    final auth = req.headers['authorization'] ?? '';
    if (!auth.startsWith('Bearer ')) {
      return Response(401,
          body: jsonEncode(_err(1001, 'Unauthorized')),
          headers: {'content-type': 'application/json'});
    }
    return inner(req);
  };
}

// --------------------------------------------------------------------------
// Helpers
// --------------------------------------------------------------------------

Future<Map<String, dynamic>> _readJson(Request req) async {
  final body = await req.readAsString();
  if (body.isEmpty) return {};
  try {
    final parsed = jsonDecode(body);
    if (parsed is Map<String, dynamic>) return parsed;
  } catch (_) {}
  return {};
}

Response _json(Map<String, Object?> data) {
  return Response.ok(
    jsonEncode(data),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

Map<String, Object?> _ok(Object? data) =>
    {'code': 0, 'message': 'ok', 'data': data};

Map<String, Object?> _err(int code, String message) =>
    {'code': code, 'message': message};
