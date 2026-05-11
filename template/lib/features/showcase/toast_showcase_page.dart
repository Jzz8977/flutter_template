import 'package:flutter/material.dart';

import '../../core/ui/app_toast.dart';

class ToastShowcasePage extends StatelessWidget {
  const ToastShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Toast Showcase')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            FilledButton(
              onPressed: () => AppToast.success('Saved successfully'),
              child: const Text('Success'),
            ),
            FilledButton(
              onPressed: () => AppToast.error('Network error'),
              child: const Text('Error'),
            ),
            FilledButton(
              onPressed: () => AppToast.warning('Field is invalid'),
              child: const Text('Warning'),
            ),
            FilledButton(
              onPressed: () => AppToast.info('Update available'),
              child: const Text('Info'),
            ),
            const Divider(),
            FilledButton.tonal(
              onPressed: () => AppToast.success(
                'Toast at top',
                position: ToastPosition.top,
              ),
              child: const Text('Top position'),
            ),
            FilledButton.tonal(
              onPressed: () {
                AppToast.info('First');
                AppToast.warning('Second');
                AppToast.success('Third');
              },
              child: const Text('Queue (3 toasts)'),
            ),
          ],
        ),
      ),
    );
  }
}
