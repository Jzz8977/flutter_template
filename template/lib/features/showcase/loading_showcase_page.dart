import 'package:flutter/material.dart';

import '../../core/ui/app_loading.dart';
import '../../core/ui/app_toast.dart';

class LoadingShowcasePage extends StatelessWidget {
  const LoadingShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loading Showcase')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            FilledButton(
              onPressed: () async {
                AppLoading.show(message: 'Loading…');
                await Future<void>.delayed(const Duration(seconds: 2));
                AppLoading.hide();
              },
              child: const Text('show / hide (2s)'),
            ),
            FilledButton.tonal(
              onPressed: () async {
                final result = await AppLoading.runWithLoading<int>(
                  () async {
                    await Future<void>.delayed(const Duration(seconds: 2));
                    return 42;
                  },
                  message: 'Running task…',
                );
                AppToast.success('runWithLoading => $result');
              },
              child: const Text('runWithLoading'),
            ),
            FilledButton.tonal(
              onPressed: () async {
                // 模拟并发：两次 show + 两次 hide，应能正确闭合
                AppLoading.show(message: 'A');
                AppLoading.show(message: 'B');
                await Future<void>.delayed(const Duration(seconds: 2));
                AppLoading.hide();
                await Future<void>.delayed(const Duration(seconds: 1));
                AppLoading.hide();
              },
              child: const Text('Nested counter (3s total)'),
            ),
          ],
        ),
      ),
    );
  }
}
