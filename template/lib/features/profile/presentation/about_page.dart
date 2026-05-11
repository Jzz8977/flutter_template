import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Column(
              children: [
                const FlutterLogo(size: 64),
                const SizedBox(height: 12),
                Text('Flutter Template', style: theme.textTheme.titleLarge),
                Text('v1.0.0', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 32),
          ListTile(
            leading: const Icon(Icons.build),
            title: const Text('Stack'),
            subtitle: const Text(
              'Riverpod · Freezed · go_router · Dio · Talker · intl',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.copyright),
            title: const Text('© 2025 Flutter Template'),
          ),
        ],
      ),
    );
  }
}
