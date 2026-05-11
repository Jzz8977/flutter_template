import 'package:flutter/material.dart';

import 'app_text_field.dart';

class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.hint,
    this.enabled = true,
    this.autofocus = false,
  });

  final String? value;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? hint;
  final bool enabled;
  final bool autofocus;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late String _current;

  @override
  void initState() {
    super.initState();
    _current = widget.value ?? '';
  }

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != _current) {
      _current = widget.value!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      value: _current,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      hint: widget.hint,
      textInputAction: TextInputAction.search,
      keyboardType: TextInputType.text,
      prefix: const Icon(Icons.search),
      suffix: _current.isEmpty
          ? null
          : IconButton(
              icon: const Icon(Icons.close),
              onPressed: widget.enabled
                  ? () {
                      setState(() => _current = '');
                      widget.onChanged?.call('');
                    }
                  : null,
            ),
      onChanged: (v) {
        setState(() => _current = v);
        widget.onChanged?.call(v);
      },
      onSubmitted: widget.onSubmitted,
    );
  }
}
