import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/env.dart';
import '../logger/app_logger.dart';
import '../storage/secure_storage_service.dart';
import '../ui/app_toast.dart';

part 'websocket_service.g.dart';

enum WsState { idle, connecting, connected, disconnected, error }

class WebSocketService {
  WebSocketService({
    required this.url,
    required this.secureStorage,
    this.heartbeatInterval = const Duration(seconds: 30),
    this.maxReconnectDelay = const Duration(seconds: 30),
  });

  final String url;
  final SecureStorageService secureStorage;
  final Duration heartbeatInterval;
  final Duration maxReconnectDelay;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _heartbeat;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  bool _intentionalClose = false;

  final _stateController = StreamController<WsState>.broadcast();
  final _messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  WsState _state = WsState.idle;
  WsState get state => _state;
  Stream<WsState> get stateStream => _stateController.stream;
  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  Future<void> connect() async {
    if (_state == WsState.connecting || _state == WsState.connected) return;
    if (url.isEmpty) {
      AppLogger.warning('WebSocket: empty URL, skip connect');
      return;
    }
    _intentionalClose = false;
    _setState(WsState.connecting);

    final token = await secureStorage.getAccessToken();
    final uri = Uri.parse(url).replace(queryParameters: {
      ...Uri.parse(url).queryParameters,
      if (token != null && token.isNotEmpty) 'token': token,
    });

    try {
      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready.timeout(const Duration(seconds: 10));
      _setState(WsState.connected);
      _reconnectAttempts = 0;
      _startHeartbeat();
      _sub = _channel!.stream.listen(
        _onData,
        onDone: _onDone,
        onError: _onError,
        cancelOnError: true,
      );
    } catch (e, st) {
      AppLogger.error('WebSocket connect failed', e, st);
      _setState(WsState.error);
      _scheduleReconnect();
    }
  }

  Future<void> disconnect() async {
    _intentionalClose = true;
    _reconnectTimer?.cancel();
    _heartbeat?.cancel();
    await _sub?.cancel();
    _sub = null;
    await _channel?.sink.close();
    _channel = null;
    _setState(WsState.idle);
  }

  void send(Object data) {
    if (_state != WsState.connected || _channel == null) {
      AppLogger.warning('WebSocket: not connected, drop send');
      return;
    }
    final encoded = data is String ? data : jsonEncode(data);
    _channel!.sink.add(encoded);
  }

  void _onData(dynamic raw) {
    try {
      final str = raw is String
          ? raw
          : raw is List<int>
              ? utf8.decode(raw)
              : raw.toString();
      final decoded = jsonDecode(str);
      if (decoded is Map<String, dynamic>) {
        _messageController.add(decoded);
      }
    } catch (e) {
      AppLogger.warning('WebSocket: bad payload: $e');
    }
  }

  void _onDone() {
    if (_intentionalClose) return;
    if (_state == WsState.connected) {
      AppToast.warning('Disconnected, reconnecting…');
    }
    _setState(WsState.disconnected);
    _scheduleReconnect();
  }

  void _onError(Object error, StackTrace st) {
    AppLogger.error('WebSocket error', error, st);
    _setState(WsState.error);
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_intentionalClose) return;
    _reconnectTimer?.cancel();
    final secs = math.min(
      maxReconnectDelay.inSeconds,
      math.pow(2, _reconnectAttempts).toInt(),
    );
    _reconnectAttempts++;
    _reconnectTimer = Timer(Duration(seconds: secs), connect);
  }

  void _startHeartbeat() {
    _heartbeat?.cancel();
    _heartbeat = Timer.periodic(heartbeatInterval, (_) {
      send({'type': 'ping', 'ts': DateTime.now().millisecondsSinceEpoch});
    });
  }

  void _setState(WsState s) {
    if (_state == s) return;
    _state = s;
    _stateController.add(s);
  }

  void dispose() {
    disconnect();
    _stateController.close();
    _messageController.close();
  }
}

@Riverpod(keepAlive: true)
WebSocketService webSocketService(Ref ref) {
  final service = WebSocketService(
    url: Env.wsUrl,
    secureStorage: ref.watch(secureStorageServiceProvider),
  );
  ref.onDispose(service.dispose);
  return service;
}

/// 把 WS 服务的状态流桥接到 Riverpod。
@Riverpod(keepAlive: true)
class WebSocketStateController extends _$WebSocketStateController {
  @override
  WsState build() {
    final service = ref.watch(webSocketServiceProvider);
    final sub = service.stateStream.listen((s) => state = s);
    ref.onDispose(sub.cancel);
    return service.state;
  }
}
