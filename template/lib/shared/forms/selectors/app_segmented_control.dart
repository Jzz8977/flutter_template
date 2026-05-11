import 'package:flutter/material.dart';

import '../field_shell.dart';

class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    this.value,
    this.onChanged,
    required this.items,
    required this.itemLabel,
    this.itemIcon,
    this.label,
    this.errorText,
    this.enabled = true,
    this.required = false,
  });

  final T? value;
  final ValueChanged<T>? onChanged;
  final List<T> items;
  final String Function(T item) itemLabel;
  final IconData? Function(T item)? itemIcon;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final selected = value != null && items.contains(value) ? {value as T} : <T>{};
    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: SegmentedButton<T>(
        segments: items
            .map((e) => ButtonSegment<T>(
                  value: e,
                  label: Text(itemLabel(e)),
                  icon: itemIcon != null && itemIcon!(e) != null
                      ? Icon(itemIcon!(e))
                      : null,
                ))
            .toList(),
        selected: selected,
        emptySelectionAllowed: true,
        onSelectionChanged: enabled
            ? (s) {
                if (s.isNotEmpty) onChanged?.call(s.first);
              }
            : null,
      ),
    );
  }
}
