import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../field_shell.dart';
import '../form_state.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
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
    this.maxLines = 1,
    this.minLines,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.prefix,
    this.suffix,
    this.autofocus = false,
    this.onSubmitted,
    this.focusNode,
    this.showCounter = false,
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
  final int? maxLines;
  final int? minLines;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefix;
  final Widget? suffix;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool showCounter;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late TextEditingController _controller;
  String? _internalError;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != _controller.text) {
      _controller.value = _controller.value.copyWith(
        text: widget.value!,
        selection: TextSelection.collapsed(offset: widget.value!.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleChanged(String v) {
    widget.onChanged?.call(v);
    if (!_touched) _touched = true;
    if (widget.validator != null) {
      setState(() => _internalError = widget.validator!(v));
    }
  }

  @override
  Widget build(BuildContext context) {
    final shownError = widget.errorText ??
        (_touched && widget.validator != null ? _internalError : null);

    return AppFieldShell(
      label: widget.label,
      required: widget.required,
      enabled: widget.enabled,
      errorText: shownError,
      helperText: widget.helperText,
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        maxLength: widget.maxLength,
        maxLines: widget.obscureText ? 1 : widget.maxLines,
        minLines: widget.minLines,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        inputFormatters: widget.inputFormatters,
        onChanged: _handleChanged,
        onSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: widget.prefix,
          suffixIcon: widget.suffix,
          counterText: widget.showCounter ? null : '',
        ),
      ),
    );
  }
}
