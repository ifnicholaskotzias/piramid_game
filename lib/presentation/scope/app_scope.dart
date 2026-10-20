import 'package:flutter/material.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/theme_viewmodel.dart';
import 'view_model_factory.dart';

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.authViewModel,
    required this.themeViewModel,
    required this.viewModels,
    required super.child,
  });

  final AuthViewModel authViewModel;
  final ThemeViewModel themeViewModel;
  final ViewModelFactory viewModels;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado no contexto.');
    return scope!;
  }

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) => false;
}
