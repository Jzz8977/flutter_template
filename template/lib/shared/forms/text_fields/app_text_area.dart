import 'package:flutter/material.dart';

import '../form_state.dart';
import 'app_text_field.dart';

class AppTextArea extends StatelessWidget {
  const AppTextArea({
    super.key,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.validator,
    this.maxLength,
    this.minLines = 3,
    this.maxLines = 8,
  });

  final String? value;
  final ValueChanged<String>? onChanged;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool required;
  final AppFieldValidator<String>? validator;
  final int? maxLength;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      value: value,
      onChanged: onChanged,
      label: label,
      hint: hint,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      required: required,
      validator: validator,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      showCounter: maxLength != null,
      keyboardType: TextInputType.multiline,
    );
  }
}
