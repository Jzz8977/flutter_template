import 'package:flutter/material.dart';

import '../field_shell.dart';

const List<Color> _defaultPalette = [
  Color(0xFFD32F2F),
  Color(0xFFC2185B),
  Color(0xFF7B1FA2),
  Color(0xFF512DA8),
  Color(0xFF303F9F),
  Color(0xFF1976D2),
  Color(0xFF0288D1),
  Color(0xFF0097A7),
  Color(0xFF00796B),
  Color(0xFF388E3C),
  Color(0xFF689F38),
  Color(0xFFAFB42B),
  Color(0xFFFBC02D),
  Color(0xFFFFA000),
  Color(0xFFF57C00),
  Color(0xFFE64A19),
  Color(0xFF5D4037),
  Color(0xFF616161),
  Color(0xFF455A64),
  Color(0xFF000000),
];

class AppColorPicker extends StatelessWidget {
  const AppColorPicker({
    super.key,
    this.value,
    this.onChanged,
    this.label,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.palette = _defaultPalette,
    this.tileSize = 32,
  });

  final Color? value;
  final ValueChanged<Color?>? onChanged;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool required;
  final List<Color> palette;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: palette.map((c) {
          final selected = value == c;
          return GestureDetector(
            onTap: enabled ? () => onChanged?.call(c) : null,
            child: Container(
              width: tileSize,
              height: tileSize,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? Colors.white : Colors.transparent,
                  width: 2,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: c.withValues(alpha: 0.5),
                          blurRadius: 6,
                          spreadRadius: 1,
                        )
                      ]
                    : null,
              ),
              child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}
