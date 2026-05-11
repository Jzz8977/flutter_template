import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../form_state.dart';
import 'app_text_field.dart';

final RegExp _emailRegex = RegExp(
  r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
);

class AppEmailField extends StatelessWidget {
  const AppEmailField({
    super.key,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.extraValidator,
  });

  final String? value;
  final ValueChanged<String>? onChanged;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool required;
  final AppFieldValidator<String>? extraValidator;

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
      keyboardType: TextInputType.emailAddress,
      prefix: const Icon(Icons.alternate_email),
      validator: (v) {
        if (v == null || v.isEmpty) return null;
        if (!_emailRegex.hasMatch(v)) return l10n.validationInvalidEmail;
        return extraValidator?.call(v);
      },
    );
  }
}
