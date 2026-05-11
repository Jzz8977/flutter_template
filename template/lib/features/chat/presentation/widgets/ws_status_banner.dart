import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/network/websocket_service.dart';

class WsStatusBanner extends StatelessWidget implements PreferredSizeWidget {
  const WsStatusBanner({super.key, required this.state});

  final WsState state;

  String _label() {
    switch (state) {
      case WsState.idle:
        return 'Disconnected';
      case WsState.connecting:
        return 'Connecting…';
      case WsState.connected:
        return 'Connected';
      case WsState.disconnected:
        return 'Reconnecting…';
      case WsState.error:
        return 'Connection error';
    }
  }

  Color _color(ThemeData theme) {
    final s = theme.semanticColors;
    switch (state) {
      case WsState.connected:
        return s.success;
      case WsState.connecting:
      case WsState.disconnected:
        return s.warning;
      case WsState.error:
        return theme.colorScheme.error;
      case WsState.idle:
        return theme.colorScheme.surfaceContainerHighest;
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(20);

  @override
  Widget build(BuildContext context) {
    if (state == WsState.connected) {
      return const SizedBox(height: 20);
    }
    final theme = Theme.of(context);
    return Container(
      height: 20,
      color: _color(theme),
      alignment: Alignment.center,
      child: Text(
        _label(),
        style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
      ),
    );
  }
}
