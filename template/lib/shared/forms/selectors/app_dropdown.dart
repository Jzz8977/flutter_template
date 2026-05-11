import 'package:flutter/material.dart';

import '../field_shell.dart';

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    this.value,
    this.onChanged,
    required this.items,
    required this.itemLabel,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.required = false,
  });

  final T? value;
  final ValueChanged<T?>? onChanged;
  final List<T> items;
  final String Function(T item) itemLabel;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      helperText: helperText,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        items: items
            .map((e) => DropdownMenuItem<T>(value: e, child: Text(itemLabel(e))))
            .toList(),
        onChanged: enabled ? onChanged : null,
        decoration: InputDecoration(
          hintText: hint,
        ),
        isExpanded: true,
      ),
    );
  }
}
