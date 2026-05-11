import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/route_names.dart';

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  static const _rooms = <({String id, String title, String subtitle})>[
    (id: 'general', title: 'General', subtitle: 'Demo room — try typing'),
    (id: 'devops', title: 'DevOps', subtitle: 'Reconnect test'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: ListView.separated(
        itemCount: _rooms.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final room = _rooms[i];
          return ListTile(
            leading: CircleAvatar(child: Text(room.title[0])),
            title: Text(room.title),
            subtitle: Text(room.subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.pushNamed(
              RouteNames.chatRoom,
              pathParameters: {'roomId': room.id},
              extra: room.title,
            ),
          );
        },
      ),
    );
  }
}
