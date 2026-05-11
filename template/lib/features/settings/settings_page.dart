import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/route_names.dart';
import '../../app/theme/theme_provider.dart';
import '../../core/cache/cache_service.dart';
import '../../core/ui/app_dialog.dart';
import '../../core/ui/app_loading.dart';
import '../../core/ui/app_toast.dart';
import '../../l10n/generated/app_localizations.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: const Text('Theme'),
            subtitle: Text(themeMode.name),
            trailing: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {themeMode},
              onSelectionChanged: (s) => ref
                  .read(themeModeControllerProvider.notifier)
                  .setMode(s.first),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            subtitle: Text(locale?.languageCode ?? 'system'),
            onTap: () async {
              final selected = await showModalBottomSheet<Locale?>(
                context: context,
                builder: (ctx) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        title: const Text('System'),
                        onTap: () => Navigator.pop(ctx, null),
                      ),
                      ListTile(
                        title: const Text('中文'),
                        onTap: () =>
                            Navigator.pop(ctx, const Locale('zh')),
                      ),
                      ListTile(
                        title: const Text('English'),
                        onTap: () =>
                            Navigator.pop(ctx, const Locale('en')),
                      ),
                    ],
                  ),
                ),
              );
              if (!context.mounted) return;
              await ref
                  .read(localeControllerProvider.notifier)
                  .setLocale(selected);
            },
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('Clear cache'),
            subtitle: const Text('HTTP cache + image cache'),
            onTap: () async {
              final ok = await AppDialog.confirm(
                title: 'Clear cache',
                message: 'Clear all HTTP and image caches?',
              );
              if (!ok) return;
              await AppLoading.runWithLoading(
                () => ref.read(cacheServiceProvider).clearAll(),
                message: 'Clearing…',
              );
              AppToast.success('Cache cleared');
            },
          ),
          ListTile(
            leading: const Icon(Icons.science_outlined),
            title: const Text('Component showcase'),
            onTap: () => context.pushNamed(RouteNames.showcase),
            trailing: const Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(AppLocalizations.of(context).titleInfo),
            onTap: () => context.pushNamed(RouteNames.profileAbout),
            trailing: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
