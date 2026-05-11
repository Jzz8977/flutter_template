import 'package:flutter/material.dart';

import '../field_shell.dart';

class AppUploadFile {
  const AppUploadFile({
    required this.name,
    this.size,
    this.thumbnailUrl,
    this.progress,
    this.url,
  });

  final String name;
  final int? size;
  final String? thumbnailUrl;
  final double? progress;
  final String? url;
}

class AppFileUploadField extends StatelessWidget {
  const AppFileUploadField({
    super.key,
    this.value,
    this.onPick,
    this.onRemove,
    this.label,
    this.errorText,
    this.enabled = true,
    this.required = false,
    this.maxFiles = 1,
  });

  final List<AppUploadFile>? value;
  final VoidCallback? onPick;
  final ValueChanged<int>? onRemove;
  final String? label;
  final String? errorText;
  final bool enabled;
  final bool required;
  final int maxFiles;

  @override
  Widget build(BuildContext context) {
    final files = value ?? const [];
    final theme = Theme.of(context);

    return AppFieldShell(
      label: label,
      required: required,
      enabled: enabled,
      errorText: errorText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...files.asMap().entries.map((entry) {
            final i = entry.key;
            final f = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.insert_drive_file),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(f.name, overflow: TextOverflow.ellipsis),
                        if (f.progress != null && f.progress! < 1) ...[
                          const SizedBox(height: 4),
                          LinearProgressIndicator(value: f.progress),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: enabled ? () => onRemove?.call(i) : null,
                  ),
                ],
              ),
            );
          }),
          if (files.length < maxFiles)
            OutlinedButton.icon(
              onPressed: enabled ? onPick : null,
              icon: const Icon(Icons.upload_file),
              label: const Text('Choose file'),
            ),
        ],
      ),
    );
  }
}
