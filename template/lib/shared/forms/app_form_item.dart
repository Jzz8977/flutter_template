import 'package:flutter/material.dart';

enum AppFormItemLayout { horizontal, vertical }

/// 单行字段容器：标题 + 内容。
/// 与 AppFieldShell 的区别：FormItem 关心 row 布局；FieldShell 关心字段内部装饰。
class AppFormItem extends StatelessWidget {
  const AppFormItem({
    super.key,
    required this.label,
    required this.child,
    this.layout = AppFormItemLayout.vertical,
    this.required = false,
    this.helperText,
    this.labelWidth = 96,
  });

  final String label;
  final Widget child;
  final AppFormItemLayout layout;
  final bool required;
  final String? helperText;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelWidget = RichText(
      text: TextSpan(
        style: theme.textTheme.bodyMedium,
        children: [
          if (required)
            TextSpan(
              text: '* ',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          TextSpan(text: label),
        ],
      ),
    );

    if (layout == AppFormItemLayout.horizontal) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: labelWidth, child: labelWidget),
          Expanded(child: child),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: labelWidget,
        ),
        child,
        if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              helperText!,
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
