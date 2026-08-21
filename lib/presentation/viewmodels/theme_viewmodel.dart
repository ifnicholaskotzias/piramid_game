import 'package:flutter/material.dart';
import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/facade/student_facade.dart';

class ThemeViewModel {
  ThemeViewModel(this._facade) {
    loadThemeCommand = Command0<bool>(_loadTheme);
    toggleThemeCommand = Command1<void, bool>(_toggleTheme);
  }

  final StudentFacade _facade;

  final Signal<bool> isDarkMode = signal(false);

  late final Command0<bool> loadThemeCommand;
  late final Command1<void, bool> toggleThemeCommand;

  ThemeMode get themeMode => isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  void setInitial(bool isDark) => isDarkMode.value = isDark;

  Future<Result<bool>> _loadTheme() async {
    final result = await _facade.loadSavedTheme();
    result.fold(
      onSuccess: (isDark) => isDarkMode.value = isDark,
      onFailure: (_) => isDarkMode.value = false,
    );
    return result;
  }

  Future<Result<void>> _toggleTheme(bool isDark) async {
    isDarkMode.value = isDark;
    return _facade.changeTheme(isDark: isDark);
  }
}
