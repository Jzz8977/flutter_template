import 'package:flutter/material.dart';

import 'dialog_showcase_page.dart';
import 'form_showcase_page.dart';
import 'loading_showcase_page.dart';
import 'toast_showcase_page.dart';

class ShowcaseHomePage extends StatelessWidget {
  const ShowcaseHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <({String title, String subtitle, IconData icon, Widget page})>[
      (
        title: 'Forms',
        subtitle: 'shared/forms 全部组件',
        icon: Icons.list_alt,
        page: const FormShowcasePage(),
      ),
      (
        title: 'Toast',
        subtitle: 'success / error / warning / info',
        icon: Icons.notifications_active_outlined,
        page: const ToastShowcasePage(),
      ),
      (
        title: 'Dialog',
        subtitle: 'alert / confirm / dangerous / custom',
        icon: Icons.chat_bubble_outline,
        page: const DialogShowcasePage(),
      ),
      (
        title: 'Loading',
        subtitle: 'show / runWithLoading / counter',
        icon: Icons.hourglass_top,
        page: const LoadingShowcasePage(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Showcase')),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final item = items[i];
          return ListTile(
            leading: Icon(item.icon),
            title: Text(item.title),
            subtitle: Text(item.subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => item.page),
            ),
          );
        },
      ),
    );
  }
}
