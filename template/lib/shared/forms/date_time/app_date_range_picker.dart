import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../field_shell.dart';

typedef AppDateRange = ({DateTime start, DateTime end});

class AppDateRangePicker extends StatelessWidget {
  const AppDateRangePicker({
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

  final AppDateRange? value;
  final ValueChanged<AppDateRange?>? onChanged;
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
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: value == null
          ? null
          : DateTimeRange(start: value!.start, end: value!.end),
      firstDate: firstDate ?? DateTime(1900),
      lastDate: lastDate ?? DateTime(now.year + 50),
    );
    if (picked != null) {
      onChanged?.call((start: picked.start, end: picked.end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat(format ?? 'yyyy-MM-dd');
    final text = value == null
        ? ''
        : '${df.format(value!.start)} ~ ${df.format(value!.end)}';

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
                : const Icon(Icons.date_range),
          ),
          child: Text(text),
        ),
      ),
    );
  }
}
