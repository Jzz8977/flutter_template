import 'package:flutter/material.dart';

import '../form_state.dart';
import 'app_text_field.dart';

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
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
    this.textInputAction,
    this.onSubmitted,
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
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      value: widget.value,
      onChanged: widget.onChanged,
      label: widget.label,
      hint: widget.hint,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      required: widget.required,
      validator: widget.validator,
      obscureText: _obscured,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      keyboardType: TextInputType.visiblePassword,
      suffix: IconButton(
        icon: Icon(_obscured ? Icons.visibility_off : Icons.visibility),
        onPressed:
            widget.enabled ? () => setState(() => _obscured = !_obscured) : null,
        tooltip: _obscured ? 'Show' : 'Hide',
      ),
    );
  }
}
