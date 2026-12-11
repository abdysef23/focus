import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/locale_provider.dart';

const String _themeModePrefKey = 'app_theme_mode';
const String _designDirectionPrefKey = 'design_lab_direction_index';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_themeModePrefKey);
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    final serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeModePrefKey, serialized);
  }

  Future<void> toggleLightDark(Brightness currentBrightness) async {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(next);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class DesignDirectionNotifier extends Notifier<int> {
  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getInt(_designDirectionPrefKey) ?? 0;
    if (saved < 0 || saved > 7) return 0;
    return saved;
  }

  Future<void> select(int index) async {
    if (index < 0 || index > 7) return;
    state = index;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_designDirectionPrefKey, index);
  }
}

final designDirectionProvider = NotifierProvider<DesignDirectionNotifier, int>(
  DesignDirectionNotifier.new,
);
