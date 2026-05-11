import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/websocket_service.dart';
import '../state/chat_room_notifier.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/message_bubble.dart';
import 'widgets/ws_status_banner.dart';

class ChatRoomPage extends ConsumerStatefulWidget {
  const ChatRoomPage({super.key, required this.roomId, this.title});

  final String roomId;
  final String? title;

  @override
  ConsumerState<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends ConsumerState<ChatRoomPage> {
  final _scrollController = ScrollController();
  static const String _meId = 'me';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(webSocketServiceProvider).connect();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    // ListView 反向滚动：到顶部对应 maxScrollExtent。
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 80) {
      ref.read(chatRoomProvider(widget.roomId).notifier).loadOlder();
    }
  }

  Future<void> _send(String text) async {
    await ref
        .read(chatRoomProvider(widget.roomId).notifier)
        .send(text, senderId: _meId);
  }

  @override
  Widget build(BuildContext context) {
    final asyncMessages =
        ref.watch(chatRoomProvider(widget.roomId));
    final wsState = ref.watch(webSocketStateControllerProvider);
    final notifier =
        ref.read(chatRoomProvider(widget.roomId).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? widget.roomId),
        bottom: WsStatusBanner(state: wsState),
      ),
      body: Column(
        children: [
          Expanded(
            child: asyncMessages.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (messages) {
                if (messages.isEmpty) {
                  return const Center(child: Text('Say hi 👋'));
                }
                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  itemCount:
                      messages.length + (notifier.reachedTop ? 0 : 1),
                  itemBuilder: (context, index) {
                    if (!notifier.reachedTop && index == messages.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }
                    final msg = messages[messages.length - 1 - index];
                    return MessageBubble(
                      message: msg,
                      isMe: msg.senderId == _meId,
                      onRetry: () => notifier.retry(msg),
                    );
                  },
                );
              },
            ),
          ),
          ChatInputBar(onSend: _send),
        ],
      ),
    );
  }
}
