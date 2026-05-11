import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../form_state.dart';
import 'app_text_field.dart';

class AppNumberField extends StatelessWidget {
  const AppNumberField({
    super.key,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.min,
    this.max,
    this.allowDecimal = false,
    this.allowNegative = false,
    this.decimalDigits = 2,
    this.extraValidator,
  });

  final num? value;
  final ValueChanged<num?>? onChanged;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool required;
  final num? min;
  final num? max;
  final bool allowDecimal;
  final bool allowNegative;
  final int decimalDigits;
  final AppFieldValidator<num?>? extraValidator;

  String? _format(num? value) => value?.toString();

  num? _parse(String text) {
    if (text.isEmpty || text == '-') return null;
    return allowDecimal ? num.tryParse(text) : int.tryParse(text);
  }

  @override
  Widget build(BuildContext context) {
    final pattern = StringBuffer('^');
    if (allowNegative) pattern.write('-?');
    pattern.write(r'\d*');
    if (allowDecimal) pattern.write('(\\.\\d{0,$decimalDigits})?');
    pattern.write(r'$');
    final regex = RegExp(pattern.toString());

    return AppTextField(
      value: _format(value),
      onChanged: (text) {
        onChanged?.call(_parse(text));
      },
      label: label,
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      required: required,
      keyboardType: TextInputType.numberWithOptions(
        decimal: allowDecimal,
        signed: allowNegative,
      ),
      inputFormatters: [
        TextInputFormatter.withFunction((oldValue, newValue) {
          if (newValue.text.isEmpty) return newValue;
          if (newValue.text == '-' && allowNegative) return newValue;
          return regex.hasMatch(newValue.text) ? newValue : oldValue;
        }),
      ],
      validator: (text) {
        if (text == null || text.isEmpty) return null;
        final n = _parse(text);
        if (n == null) return 'Invalid number';
        if (min != null && n < min!) return 'Min: $min';
        if (max != null && n > max!) return 'Max: $max';
        return extraValidator?.call(n);
      },
    );
  }
}
