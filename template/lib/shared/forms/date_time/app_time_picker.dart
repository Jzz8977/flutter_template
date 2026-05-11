import 'package:flutter/material.dart';

import '../field_shell.dart';

class AppTimePicker extends StatelessWidget {
  const AppTimePicker({
    super.key,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.required = false,
  });

  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?>? onChanged;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool required;

  Future<void> _open(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: value ?? TimeOfDay.now(),
    );
    if (picked != null) onChanged?.call(picked);
  }

  String _format(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final text = value == null ? '' : _format(value!);

    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: InkWell(
        onTap: enabled ? () => _open(context) : null,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            hintText: text.isEmpty ? hint : null,
            suffixIcon: value != null && enabled
                ? IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => onChanged?.call(null),
                  )
                : const Icon(Icons.schedule),
          ),
          child: Text(text),
        ),
      ),
    );
  }
}
