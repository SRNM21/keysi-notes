import 'package:flutter/material.dart';

enum AppThemeMode {
  system,
  light,
  dark;

  ThemeMode get materialThemeMode => switch (this) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };

  static AppThemeMode fromStorageValue(String? value) {
    for (final AppThemeMode mode in AppThemeMode.values) {
      if (mode.name == value) {
        return mode;
      }
    }

    return AppThemeMode.system;
  }
}
