import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'chat_message.dart';

part 'chat_storage.g.dart';

/// 聊天消息持久化抽象。当前默认内存实现；后续可换 SQLite/Drift。
abstract class ChatStorage {
  Future<List<ChatMessage>> loadMessages(
    String roomId, {
    DateTime? before,
    int limit = 30,
  });

  Future<void> save(ChatMessage message);

  Future<void> update(ChatMessage message);

  Future<void> delete(String roomId, String id);

  Future<void> clear(String roomId);

  Stream<ChatMessage> get changes;

  Future<void> dispose();
}

class MemoryChatStorage implements ChatStorage {
  final Map<String, List<ChatMessage>> _rooms = {};
  final _changes = StreamController<ChatMessage>.broadcast();

  @override
  Stream<ChatMessage> get changes => _changes.stream;

  @override
  Future<List<ChatMessage>> loadMessages(
    String roomId, {
    DateTime? before,
    int limit = 30,
  }) async {
    final list = _rooms[roomId] ?? const [];
    final filtered = before == null
        ? list
        : list.where((m) => m.sentAt.isBefore(before)).toList();
    final sorted = [...filtered]..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return sorted.length <= limit
        ? sorted
        : sorted.sublist(sorted.length - limit);
  }

  @override
  Future<void> save(ChatMessage message) async {
    final list = _rooms.putIfAbsent(message.roomId, () => []);
    list.add(message);
    _changes.add(message);
  }

  @override
  Future<void> update(ChatMessage message) async {
    final list = _rooms[message.roomId];
    if (list == null) return;
    final idx = list.indexWhere((m) => m.id == message.id);
    if (idx >= 0) {
      list[idx] = message;
      _changes.add(message);
    }
  }

  @override
  Future<void> delete(String roomId, String id) async {
    _rooms[roomId]?.removeWhere((m) => m.id == id);
  }

  @override
  Future<void> clear(String roomId) async {
    _rooms.remove(roomId);
  }

  @override
  Future<void> dispose() async {
    await _changes.close();
  }
}

@Riverpod(keepAlive: true)
ChatStorage chatStorage(Ref ref) {
  final storage = MemoryChatStorage();
  ref.onDispose(storage.dispose);
  return storage;
}
