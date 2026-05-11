import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../field_shell.dart';

class AppDateTimePicker extends StatelessWidget {
  const AppDateTimePicker({
    super.key,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.firstDate,
    this.lastDate,
    this.format,
  });

  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool required;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? format;

  Future<void> _open(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: firstDate ?? DateTime(1900),
      lastDate: lastDate ?? DateTime(now.year + 50),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: value == null
          ? TimeOfDay.now()
          : TimeOfDay.fromDateTime(value!),
    );
    if (time == null) return;
    onChanged?.call(DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat(format ?? 'yyyy-MM-dd HH:mm');
    final text = value == null ? '' : df.format(value!);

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
                : const Icon(Icons.event_note),
          ),
          child: Text(text),
        ),
      ),
    );
  }
}
