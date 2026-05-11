import 'package:flutter/material.dart';

import '../field_shell.dart';

class AppChipSelect<T> extends StatelessWidget {
  const AppChipSelect({
    super.key,
    this.value,
    this.values,
    this.onSingleChanged,
    this.onMultiChanged,
    required this.items,
    required this.itemLabel,
    this.label,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.multi = false,
  });

  final T? value;
  final List<T>? values;
  final ValueChanged<T?>? onSingleChanged;
  final ValueChanged<List<T>>? onMultiChanged;
  final List<T> items;
  final String Function(T item) itemLabel;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool required;
  final bool multi;

  void _toggleMulti(T item) {
    final current = List<T>.from(values ?? const []);
    if (current.contains(item)) {
      current.remove(item);
    } else {
      current.add(item);
    }
    onMultiChanged?.call(current);
  }

  @override
  Widget build(BuildContext context) {
    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: items.map((item) {
          final isSelected = multi
              ? (values ?? const []).contains(item)
              : value == item;
          return ChoiceChip(
            label: Text(itemLabel(item)),
            selected: isSelected,
            onSelected: enabled
                ? (sel) {
                    if (multi) {
                      _toggleMulti(item);
                    } else {
                      onSingleChanged?.call(sel ? item : null);
                    }
                  }
                : null,
          );
        }).toList(),
      ),
    );
  }
}
