import 'package:flutter/material.dart';

/// 表单字段的统一外壳：label（含 *）+ 内容 + 错误/辅助文案。
class AppFieldShell extends StatelessWidget {
  const AppFieldShell({
    super.key,
    this.label,
    this.errorText,
    this.helperText,
    this.required = false,
    this.enabled = true,
    required this.child,
  });

  final String? label;
  final String? errorText;
  final String? helperText;
  final bool required;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null && label!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.labelLarge?.copyWith(
                  color: enabled
                      ? theme.colorScheme.onSurface
                      : theme.disabledColor,
                ),
                children: [
                  if (required)
                    TextSpan(
                      text: '* ',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  TextSpan(text: label),
                ],
              ),
            ),
          ),
        Opacity(opacity: enabled ? 1 : 0.6, child: child),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          )
        else if (helperText != null && helperText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              helperText!,
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
