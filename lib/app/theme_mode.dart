import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Follows the device until the user picks light or dark, then keeps that.
class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  static const _key = 'isDarkTheme';

  @override
  Future<ThemeMode> build() async {
    try {
      return switch (await SharedPreferencesAsync().getBool(_key)) {
        null => ThemeMode.system,
        true => ThemeMode.dark,
        false => ThemeMode.light,
      };
    } on Exception {
      // Not worth stopping the app for.
      return ThemeMode.system;
    }
  }

  Future<void> setDark(bool isDark) async {
    state = AsyncData(isDark ? ThemeMode.dark : ThemeMode.light);
    await SharedPreferencesAsync().setBool(_key, isDark);
  }
}

final themeModeProvider = AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
  retry: (_, _) => null,
);
