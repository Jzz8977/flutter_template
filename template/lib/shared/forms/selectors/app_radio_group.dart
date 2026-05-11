import 'package:flutter/material.dart';

import '../field_shell.dart';

enum AppRadioAxis { vertical, horizontal }

class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    super.key,
    this.value,
    this.onChanged,
    required this.items,
    required this.itemLabel,
    this.label,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.axis = AppRadioAxis.vertical,
  });

  final T? value;
  final ValueChanged<T?>? onChanged;
  final List<T> items;
  final String Function(T item) itemLabel;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool required;
  final AppRadioAxis axis;

  @override
  Widget build(BuildContext context) {
    final tiles = items.map((item) {
      return InkWell(
        onTap: enabled ? () => onChanged?.call(item) : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Radio<T>(value: item),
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
      child: RadioGroup<T>(
        groupValue: value,
        onChanged: enabled
            ? (T? next) => onChanged?.call(next)
            : (_) {},
        child: axis == AppRadioAxis.vertical
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: tiles,
              )
            : Wrap(spacing: 12, runSpacing: 4, children: tiles),
      ),
    );
  }
}
