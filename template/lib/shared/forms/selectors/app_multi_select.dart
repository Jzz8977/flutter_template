import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../field_shell.dart';

class AppMultiSelect<T> extends StatelessWidget {
  const AppMultiSelect({
    super.key,
    this.value,
    this.onChanged,
    required this.items,
    required this.itemLabel,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.required = false,
  });

  final List<T>? value;
  final ValueChanged<List<T>>? onChanged;
  final List<T> items;
  final String Function(T item) itemLabel;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool required;

  Future<void> _openSheet(BuildContext context) async {
    final selected = List<T>.from(value ?? const []);
    final result = await showModalBottomSheet<List<T>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final l10n = AppLocalizations.of(ctx);
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.7,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label ?? '',
                              style: Theme.of(ctx).textTheme.titleMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(selected),
                            child: Text(l10n.btnConfirm),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: items.map((item) {
                          final on = selected.contains(item);
                          return CheckboxListTile(
                            title: Text(itemLabel(item)),
                            value: on,
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  if (!on) selected.add(item);
                                } else {
                                  selected.remove(item);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (result != null) onChanged?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayItems = value ?? const [];
    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: InkWell(
        onTap: enabled ? () => _openSheet(context) : null,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            hintText: displayItems.isEmpty ? hint : null,
            suffixIcon: const Icon(Icons.arrow_drop_down),
          ),
          child: displayItems.isEmpty
              ? const SizedBox.shrink()
              : Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: displayItems
                      .cast<T>()
                      .map((e) => Chip(
                            label: Text(itemLabel(e)),
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
        ),
      ),
    );
  }
}
