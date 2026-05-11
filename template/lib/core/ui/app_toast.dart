import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import 'global_keys.dart';

enum ToastPosition { top, bottom }

enum _ToastSeverity { success, error, warning, info }

class _ToastConfig {
  _ToastConfig({
    required this.message,
    required this.severity,
    required this.duration,
    required this.position,
  });

  final String message;
  final _ToastSeverity severity;
  final Duration duration;
  final ToastPosition position;
}

class AppToast {
  AppToast._();

  static const Duration _defaultDuration = Duration(seconds: 2);
  static final List<_ToastConfig> _queue = [];
  static bool _showing = false;

  static void success(
    String message, {
    Duration duration = _defaultDuration,
    ToastPosition position = ToastPosition.bottom,
  }) =>
      _enqueue(message, _ToastSeverity.success, duration, position);

  static void error(
    String message, {
    Duration duration = _defaultDuration,
    ToastPosition position = ToastPosition.bottom,
  }) =>
      _enqueue(message, _ToastSeverity.error, duration, position);

  static void warning(
    String message, {
    Duration duration = _defaultDuration,
    ToastPosition position = ToastPosition.bottom,
  }) =>
      _enqueue(message, _ToastSeverity.warning, duration, position);

  static void info(
    String message, {
    Duration duration = _defaultDuration,
    ToastPosition position = ToastPosition.bottom,
  }) =>
      _enqueue(message, _ToastSeverity.info, duration, position);

  static void clear() {
    _queue.clear();
  }

  static void _enqueue(
    String message,
    _ToastSeverity severity,
    Duration duration,
    ToastPosition position,
  ) {
    _queue.add(_ToastConfig(
      message: message,
      severity: severity,
      duration: duration,
      position: position,
    ));
    if (!_showing) _showNext();
  }

  static void _showNext() {
    if (_queue.isEmpty) {
      _showing = false;
      return;
    }
    final overlay = rootNavigator?.overlay;
    if (overlay == null) {
      _showing = false;
      return;
    }
    _showing = true;
    final cfg = _queue.removeAt(0);
    late OverlayEntry entry;
    entry = OverlayEntry(builder: (_) {
      return _ToastWidget(
        config: cfg,
        onDismissed: () {
          entry.remove();
          _showNext();
        },
      );
    });
    overlay.insert(entry);
  }
}

class _ToastWidget extends StatefulWidget {
  const _ToastWidget({required this.config, required this.onDismissed});

  final _ToastConfig config;
  final VoidCallback onDismissed;

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addStatusListener((status) {
        if (status == AnimationStatus.dismissed) widget.onDismissed();
      });
    _ctrl.forward();
    Future.delayed(widget.config.duration, () {
      if (!mounted) return;
      _ctrl.reverse();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  ({Color bg, Color fg, IconData icon}) _style(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.semanticColors;
    switch (widget.config.severity) {
      case _ToastSeverity.success:
        return (bg: s.success, fg: s.onSuccess, icon: Icons.check_circle);
      case _ToastSeverity.error:
        return (
          bg: theme.colorScheme.error,
          fg: theme.colorScheme.onError,
          icon: Icons.error,
        );
      case _ToastSeverity.warning:
        return (
          bg: s.warning,
          fg: s.onWarning,
          icon: Icons.warning_amber_rounded,
        );
      case _ToastSeverity.info:
        return (bg: s.info, fg: s.onInfo, icon: Icons.info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isTop = widget.config.position == ToastPosition.top;
    final style = _style(context);

    return Positioned(
      top: isTop ? media.padding.top + 16 : null,
      bottom: isTop ? null : media.padding.bottom + 32,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _ctrl,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, isTop ? -0.4 : 0.4),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut)),
            child: Align(
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: style.bg,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(style.icon, color: style.fg, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          widget.config.message,
                          style: TextStyle(color: style.fg, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
