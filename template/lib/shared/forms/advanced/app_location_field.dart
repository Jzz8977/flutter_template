import 'package:flutter/material.dart';

import '../field_shell.dart';

class AppLocation {
  const AppLocation({
    required this.address,
    this.latitude,
    this.longitude,
  });

  final String address;
  final double? latitude;
  final double? longitude;
}

typedef AppLocationPicker = Future<AppLocation?> Function(BuildContext context);

class AppLocationField extends StatelessWidget {
  const AppLocationField({
    super.key,
    this.value,
    this.onChanged,
    this.picker,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.required = false,
  });

  final AppLocation? value;
  final ValueChanged<AppLocation?>? onChanged;
  final AppLocationPicker? picker;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool required;

  Future<void> _open(BuildContext context) async {
    if (picker == null) return;
    final picked = await picker!(context);
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final text = value?.address ?? '';
    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: InkWell(
        onTap: enabled && picker != null ? () => _open(context) : null,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            hintText: text.isEmpty ? hint : null,
            suffixIcon: value != null && enabled
                ? IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => onChanged?.call(null),
                  )
                : const Icon(Icons.location_on),
          ),
          child: Text(text),
        ),
      ),
    );
  }
}
