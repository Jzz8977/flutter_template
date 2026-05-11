import 'package:flutter/material.dart';

import '../field_shell.dart';

enum AppCheckboxAxis { vertical, horizontal }

class AppCheckboxGroup<T> extends StatelessWidget {
  const AppCheckboxGroup({
    super.key,
    this.value,
    this.onChanged,
    required this.items,
    required this.itemLabel,
    this.label,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.axis = AppCheckboxAxis.vertical,
  });

  final List<T>? value;
  final ValueChanged<List<T>>? onChanged;
  final List<T> items;
  final String Function(T item) itemLabel;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool required;
  final AppCheckboxAxis axis;

  void _toggle(T item) {
    final next = List<T>.from(value ?? const []);
    if (next.contains(item)) {
      next.remove(item);
    } else {
      next.add(item);
    }
    onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final selected = value ?? const [];
    final tiles = items.map((item) {
      final isOn = selected.contains(item);
      return InkWell(
        onTap: enabled ? () => _toggle(item) : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(
                value: isOn,
                onChanged: enabled ? (_) => _toggle(item) : null,
              ),
              Text(itemLabel(item)),
            ],
          ),
        ),
      );
    }).toList();

    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: axis == AppCheckboxAxis.vertical
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: tiles,
            )
          : Wrap(spacing: 12, runSpacing: 4, children: tiles),
    );
  }
}
