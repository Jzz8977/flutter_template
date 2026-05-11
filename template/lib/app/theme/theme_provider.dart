import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/storage/prefs_service.dart';

part 'theme_provider.g.dart';

@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() {
    return ref.watch(prefsServiceProvider).getThemeMode();
  }

  Future<void> setMode(ThemeMode mode) async {
    await ref.read(prefsServiceProvider).setThemeMode(mode);
    state = mode;
  }

  Future<void> toggle() async {
    final next = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await setMode(next);
  }
}

@Riverpod(keepAlive: true)
class LocaleController extends _$LocaleController {
  @override
  Locale? build() {
    return ref.watch(prefsServiceProvider).getLocale();
  }

  Future<void> setLocale(Locale? locale) async {
    await ref.read(prefsServiceProvider).setLocale(locale);
    state = locale;
  }
}
