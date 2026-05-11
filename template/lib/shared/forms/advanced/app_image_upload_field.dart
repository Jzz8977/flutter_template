import 'package:flutter/material.dart';

import '../field_shell.dart';
import 'app_file_upload_field.dart';

class AppImageUploadField extends StatelessWidget {
  const AppImageUploadField({
    super.key,
    this.value,
    this.onPick,
    this.onRemove,
    this.label,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.maxImages = 9,
    this.tileSize = 80,
  });

  final List<AppUploadFile>? value;
  final VoidCallback? onPick;
  final ValueChanged<int>? onRemove;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool required;
  final int maxImages;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    final items = value ?? const [];
    final theme = Theme.of(context);

    Widget tile(int index, AppUploadFile file) {
      return Stack(
        children: [
          Container(
            width: tileSize,
            height: tileSize,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: file.thumbnailUrl != null
                ? Image.network(file.thumbnailUrl!, fit: BoxFit.cover)
                : const Icon(Icons.image),
          ),
          if (file.progress != null && file.progress! < 1)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: CircularProgressIndicator(
                    value: file.progress,
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
          Positioned(
            top: -2,
            right: -2,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 22, height: 22),
              icon: const CircleAvatar(
                radius: 11,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, size: 14, color: Colors.white),
              ),
              onPressed: enabled ? () => onRemove?.call(index) : null,
            ),
          ),
        ],
      );
    }

    Widget addTile() {
      return InkWell(
        onTap: enabled ? onPick : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: tileSize,
          height: tileSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: const Icon(Icons.add),
        ),
      );
    }

    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < items.length; i++) tile(i, items[i]),
          if (items.length < maxImages) addTile(),
        ],
      ),
    );
  }
}
