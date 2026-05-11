import 'package:flutter/material.dart';

import '../field_shell.dart';

class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.errorText,
    this.enabled = true,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.showValue = true,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final String? label;
  final String? errorText;
  final bool enabled;
  final double min;
  final double max;
  final int? divisions;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    return AppFieldShell(
      label: label,
      enabled: enabled,
      errorText: errorText,
      child: Row(
        children: [
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: enabled ? onChanged : null,
              label: showValue ? value.toStringAsFixed(0) : null,
            ),
          ),
          if (showValue)
            SizedBox(
              width: 48,
              child: Text(
                value.toStringAsFixed(0),
                textAlign: TextAlign.end,
              ),
            ),
        ],
      ),
    );
  }
}

class AppRangeSlider extends StatelessWidget {
  const AppRangeSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.errorText,
    this.enabled = true,
    this.min = 0,
    this.max = 100,
    this.divisions,
  });

  final RangeValues value;
  final ValueChanged<RangeValues>? onChanged;
  final String? label;
  final String? errorText;
  final bool enabled;
  final double min;
  final double max;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    return AppFieldShell(
      label: label,
      enabled: enabled,
      errorText: errorText,
      child: Column(
        children: [
          RangeSlider(
            values: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: enabled ? onChanged : null,
            labels: RangeLabels(
              value.start.toStringAsFixed(0),
              value.end.toStringAsFixed(0),
            ),
          ),
          Text(
            '${value.start.toStringAsFixed(0)} ~ ${value.end.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
