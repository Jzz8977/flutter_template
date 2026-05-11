import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/network/websocket_service.dart';
import '../data/chat_message.dart';
import '../data/chat_storage.dart';

part 'chat_room_notifier.g.dart';

const int _pageSize = 30;

@riverpod
class ChatRoomNotifier extends _$ChatRoomNotifier {
  late final WebSocketService _ws;
  late final ChatStorage _storage;
  StreamSubscription<Map<String, dynamic>>? _wsSub;
  bool _loadingOlder = false;
  bool _reachedTop = false;

  @override
  Future<List<ChatMessage>> build(String roomId) async {
    _ws = ref.watch(webSocketServiceProvider);
    _storage = ref.watch(chatStorageProvider);

    _wsSub = _ws.messages.listen(_onWsMessage);
    ref.onDispose(() async {
      await _wsSub?.cancel();
    });

    final initial = await _storage.loadMessages(roomId, limit: _pageSize);
    _reachedTop = initial.length < _pageSize;
    return initial;
  }

  bool get reachedTop => _reachedTop;
  bool get loadingOlder => _loadingOlder;

  Future<void> send(String content, {required String senderId}) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final msg = ChatMessage(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      roomId: roomId,
      senderId: senderId,
      content: trimmed,
      sentAt: DateTime.now(),
      status: MessageStatus.sending,
    );

    await _storage.save(msg);
    final current = state.value ?? const [];
    state = AsyncData([...current, msg]);

    try {
      _ws.send({
        'type': 'message',
        'room_id': roomId,
        'temp_id': msg.id,
        'content': trimmed,
      });
      // 没有真实后端，乐观当作已发送
      final updated = msg.copyWith(status: MessageStatus.sent);
      await _storage.update(updated);
      _replace(updated);
    } catch (e) {
      AppLogger.warning('ChatRoom send failed: $e');
      final failed = msg.copyWith(status: MessageStatus.failed);
      await _storage.update(failed);
      _replace(failed);
    }
  }

  Future<void> loadOlder() async {
    if (_loadingOlder || _reachedTop) return;
    _loadingOlder = true;
    final current = state.value ?? const [];
    final before = current.isEmpty ? null : current.first.sentAt;
    try {
      final older = await _storage.loadMessages(
        roomId,
        before: before,
        limit: _pageSize,
      );
      if (older.length < _pageSize) _reachedTop = true;
      state = AsyncData([...older, ...current]);
    } finally {
      _loadingOlder = false;
    }
  }

  Future<void> retry(ChatMessage msg) async {
    if (msg.status != MessageStatus.failed) return;
    final sending = msg.copyWith(status: MessageStatus.sending);
    await _storage.update(sending);
    _replace(sending);
    try {
      _ws.send({
        'type': 'message',
        'room_id': roomId,
        'temp_id': msg.id,
        'content': msg.content,
      });
      final sent = msg.copyWith(status: MessageStatus.sent);
      await _storage.update(sent);
      _replace(sent);
    } catch (_) {
      final failed = msg.copyWith(status: MessageStatus.failed);
      await _storage.update(failed);
      _replace(failed);
    }
  }

  void _onWsMessage(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    if (type != 'message') return;
    if (data['room_id'] != roomId) return;

    final incoming = ChatMessage(
      id: (data['id'] as String?) ??
          'remote_${DateTime.now().microsecondsSinceEpoch}',
      roomId: roomId,
      senderId: (data['sender_id'] as String?) ?? 'unknown',
      content: (data['content'] as String?) ?? '',
      sentAt: DateTime.tryParse((data['sent_at'] as String?) ?? '') ??
          DateTime.now(),
      status: MessageStatus.delivered,
    );

    final current = state.value ?? const [];
    _storage.save(incoming);
    state = AsyncData([...current, incoming]);
  }

  void _replace(ChatMessage msg) {
    final list = state.value;
    if (list == null) return;
    final next = [
      for (final m in list)
        if (m.id == msg.id) msg else m,
    ];
    state = AsyncData(next);
  }
}
