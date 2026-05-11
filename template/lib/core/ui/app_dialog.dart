import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../l10n/generated/app_localizations.dart';
import 'global_keys.dart';

enum _DialogKind { plain, success, error, warning, info }

class AppDialog {
  AppDialog._();

  static Future<void> alert({
    required String title,
    required String message,
    String? confirmText,
    bool barrierDismissible = true,
  }) async {
    await _show<void>(
      kind: _DialogKind.plain,
      title: title,
      message: message,
      barrierDismissible: barrierDismissible,
      actionsBuilder: (ctx) => [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(confirmText ?? AppLocalizations.of(ctx).btnOk),
        ),
      ],
    );
  }

  static Future<bool> confirm({
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    bool isDangerous = false,
    bool barrierDismissible = true,
  }) async {
    final result = await _show<bool>(
      kind: _DialogKind.plain,
      title: title,
      message: message,
      barrierDismissible: barrierDismissible,
      actionsBuilder: (ctx) {
        final l10n = AppLocalizations.of(ctx);
        final theme = Theme.of(ctx);
        return [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelText ?? l10n.btnCancel),
          ),
          FilledButton(
            style: isDangerous
                ? FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmText ?? l10n.btnConfirm),
          ),
        ];
      },
    );
    return result ?? false;
  }

  static Future<void> success({
    String? title,
    required String message,
    String? confirmText,
  }) =>
      _kindAlert(_DialogKind.success, title, message, confirmText);

  static Future<void> error({
    String? title,
    required String message,
    String? confirmText,
  }) =>
      _kindAlert(_DialogKind.error, title, message, confirmText);

  static Future<void> warning({
    String? title,
    required String message,
    String? confirmText,
  }) =>
      _kindAlert(_DialogKind.warning, title, message, confirmText);

  static Future<void> info({
    String? title,
    required String message,
    String? confirmText,
  }) =>
      _kindAlert(_DialogKind.info, title, message, confirmText);

  static Future<T?> custom<T>({
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    final ctx = rootContext;
    if (ctx == null) return Future.value(null);
    return showDialog<T>(
      context: ctx,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }

  static Future<void> _kindAlert(
    _DialogKind kind,
    String? title,
    String message,
    String? confirmText,
  ) async {
    await _show<void>(
      kind: kind,
      title: title,
      message: message,
      barrierDismissible: true,
      actionsBuilder: (ctx) => [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(confirmText ?? AppLocalizations.of(ctx).btnOk),
        ),
      ],
    );
  }

  static Future<T?> _show<T>({
    required _DialogKind kind,
    String? title,
    required String message,
    required List<Widget> Function(BuildContext ctx) actionsBuilder,
    bool barrierDismissible = true,
  }) {
    final ctx = rootContext;
    if (ctx == null) return Future.value(null);
    return showDialog<T>(
      context: ctx,
      barrierDismissible: barrierDismissible,
      builder: (dialogCtx) => _AppDialogBody(
        kind: kind,
        title: title,
        message: message,
        actions: actionsBuilder(dialogCtx),
      ),
    );
  }
}

class _AppDialogBody extends StatelessWidget {
  const _AppDialogBody({
    required this.kind,
    required this.title,
    required this.message,
    required this.actions,
  });

  final _DialogKind kind;
  final String? title;
  final String message;
  final List<Widget> actions;

  ({IconData icon, Color color})? _kindStyle(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.semanticColors;
    switch (kind) {
      case _DialogKind.plain:
        return null;
      case _DialogKind.success:
        return (icon: Icons.check_circle, color: s.success);
      case _DialogKind.error:
        return (icon: Icons.error, color: theme.colorScheme.error);
      case _DialogKind.warning:
        return (icon: Icons.warning_amber_rounded, color: s.warning);
      case _DialogKind.info:
        return (icon: Icons.info, color: s.info);
    }
  }

  String? _defaultTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    switch (kind) {
      case _DialogKind.plain:
        return null;
      case _DialogKind.success:
        return l10n.titleSuccess;
      case _DialogKind.error:
        return l10n.titleError;
      case _DialogKind.warning:
        return l10n.titleWarning;
      case _DialogKind.info:
        return l10n.titleInfo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kindStyle = _kindStyle(context);
    final resolvedTitle = title ?? _defaultTitle(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (kindStyle != null) ...[
                Icon(kindStyle.icon, color: kindStyle.color, size: 40),
                const SizedBox(height: 12),
              ],
              if (resolvedTitle != null) ...[
                Text(
                  resolvedTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    actions[i],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
