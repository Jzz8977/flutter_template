import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'global_keys.dart';

class AppLoading {
  AppLoading._();

  static OverlayEntry? _entry;
  static int _counter = 0;
  static final ValueNotifier<String?> _message = ValueNotifier<String?>(null);

  static void show({String? message}) {
    _counter++;
    if (_entry == null) {
      _message.value = message;
      _insert();
    } else if (message != null) {
      _message.value = message;
    }
  }

  static void hide() {
    if (_counter > 0) _counter--;
    if (_counter == 0) {
      _entry?.remove();
      _entry = null;
      _message.value = null;
    }
  }

  static void hideAll() {
    _counter = 0;
    _entry?.remove();
    _entry = null;
    _message.value = null;
  }

  static Future<T> runWithLoading<T>(
    Future<T> Function() task, {
    String? message,
  }) async {
    show(message: message);
    try {
      return await task();
    } finally {
      hide();
    }
  }

  static void _insert() {
    final overlay = rootNavigator?.overlay;
    if (overlay == null) return;
    final entry = OverlayEntry(
      builder: (_) => _LoadingOverlay(messageListenable: _message),
    );
    _entry = entry;
    overlay.insert(entry);
  }
}

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay({required this.messageListenable});

  final ValueListenable<String?> messageListenable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 120, maxWidth: 240),
            child: Material(
              color: theme.colorScheme.surface,
              elevation: 6,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 24),
                child: ValueListenableBuilder<String?>(
                  valueListenable: messageListenable,
                  builder: (context, message, _) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(strokeWidth: 3),
                        if (message != null && message.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
