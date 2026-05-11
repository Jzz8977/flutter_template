import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../form_state.dart';
import 'app_text_field.dart';

enum PhoneRegion { cnMainland, generic }

class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.region = PhoneRegion.cnMainland,
    this.extraValidator,
  });

  final String? value;
  final ValueChanged<String>? onChanged;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool required;
  final PhoneRegion region;
  final AppFieldValidator<String>? extraValidator;

  RegExp get _regex {
    switch (region) {
      case PhoneRegion.cnMainland:
        return RegExp(r'^1[3-9]\d{9}$');
      case PhoneRegion.generic:
        return RegExp(r'^\+?[0-9]{6,15}$');
    }
  }

  int get _maxLength => region == PhoneRegion.cnMainland ? 11 : 16;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppTextField(
      value: value,
      onChanged: onChanged,
      label: label,
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      required: required,
      keyboardType: TextInputType.phone,
      prefix: const Icon(Icons.phone),
      maxLength: _maxLength,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
      ],
      validator: (v) {
        if (v == null || v.isEmpty) return null;
        if (!_regex.hasMatch(v)) return l10n.validationInvalidPhone;
        return extraValidator?.call(v);
      },
    );
  }
}
