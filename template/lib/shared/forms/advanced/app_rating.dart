import 'package:flutter/material.dart';

import '../field_shell.dart';

class AppRating extends StatelessWidget {
  const AppRating({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.errorText,
    this.enabled = true,
    this.max = 5,
    this.size = 32,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final String? label;
  final String? errorText;
  final bool enabled;
  final int max;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.tertiary;
    return AppFieldShell(
      label: label,
      enabled: enabled,
      errorText: errorText,
      child: Row(
        children: List.generate(max, (i) {
          final filled = i < value;
          return IconButton(
            iconSize: size,
            visualDensity: VisualDensity.compact,
            onPressed: enabled
                ? () => onChanged?.call(i + 1 == value ? 0 : i + 1)
                : null,
            icon: Icon(
              filled ? Icons.star : Icons.star_border,
              color: color,
            ),
          );
        }),
      ),
    );
  }
}
