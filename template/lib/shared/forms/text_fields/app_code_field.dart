import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../field_shell.dart';

class AppCodeField extends StatefulWidget {
  const AppCodeField({
    super.key,
    this.value,
    this.onChanged,
    this.onCompleted,
    this.label,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.length = 6,
    this.autofocus = false,
  });

  final String? value;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool required;
  final int length;
  final bool autofocus;

  @override
  State<AppCodeField> createState() => _AppCodeFieldState();
}

class _AppCodeFieldState extends State<AppCodeField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value ?? '');
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant AppCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != _controller.text) {
      _controller.text = widget.value!;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    final clipped = text.length > widget.length
        ? text.substring(0, widget.length)
        : text;
    if (clipped != text) {
      _controller.text = clipped;
      _controller.selection =
          TextSelection.collapsed(offset: clipped.length);
    }
    widget.onChanged?.call(clipped);
    if (clipped.length == widget.length) {
      widget.onCompleted?.call(clipped);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filled = _controller.text;

    return AppFieldShell(
      label: widget.label,
      required: widget.required,
      enabled: widget.enabled,
      errorText: widget.errorText,
      child: GestureDetector(
        onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
        child: Stack(
          children: [
            // 占位输入框，隐藏视觉，捕获键盘输入
            Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.enabled,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                maxLength: widget.length,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: _onTextChanged,
                decoration: const InputDecoration(counterText: ''),
              ),
            ),
            IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(widget.length, (index) {
                  final hasChar = index < filled.length;
                  final isActive =
                      _focusNode.hasFocus && index == filled.length;
                  return Container(
                    width: 44,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        width: isActive ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      hasChar ? filled[index] : '',
                      style: theme.textTheme.headlineSmall,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
