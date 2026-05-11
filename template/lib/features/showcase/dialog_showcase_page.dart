import 'package:flutter/material.dart';

import '../../core/ui/app_dialog.dart';
import '../../core/ui/app_toast.dart';

class DialogShowcasePage extends StatelessWidget {
  const DialogShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dialog Showcase')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            FilledButton(
              onPressed: () => AppDialog.alert(
                title: 'Alert',
                message: 'Something to acknowledge.',
              ),
              child: const Text('Alert'),
            ),
            FilledButton(
              onPressed: () async {
                final ok = await AppDialog.confirm(
                  title: 'Save changes?',
                  message: 'Your edits will be persisted.',
                );
                AppToast.info('Confirm returned: $ok');
              },
              child: const Text('Confirm'),
            ),
            FilledButton(
              onPressed: () async {
                final ok = await AppDialog.confirm(
                  title: 'Delete item',
                  message: 'This cannot be undone.',
                  isDangerous: true,
                );
                AppToast.info('Dangerous confirm: $ok');
              },
              child: const Text('Dangerous confirm'),
            ),
            const Divider(),
            FilledButton.tonal(
              onPressed: () => AppDialog.success(message: 'Saved.'),
              child: const Text('Success'),
            ),
            FilledButton.tonal(
              onPressed: () => AppDialog.error(message: 'Operation failed.'),
              child: const Text('Error'),
            ),
            FilledButton.tonal(
              onPressed: () => AppDialog.warning(message: 'Be careful.'),
              child: const Text('Warning'),
            ),
            FilledButton.tonal(
              onPressed: () => AppDialog.info(message: 'Information.'),
              child: const Text('Info'),
            ),
            const Divider(),
            FilledButton.tonal(
              onPressed: () => AppDialog.custom(
                builder: (ctx) => AlertDialog(
                  title: const Text('Custom dialog'),
                  content: const Text('Anything goes here.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
              child: const Text('Custom'),
            ),
          ],
        ),
      ),
    );
  }
}
