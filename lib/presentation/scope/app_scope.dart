import 'package:flutter/material.dart';

import '../../domain/facade/student_facade.dart';
import '../viewmodels/theme_viewmodel.dart';

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.facade,
    required this.themeViewModel,
    required super.child,
  });

  final StudentFacade facade;
  final ThemeViewModel themeViewModel;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado no contexto.');
    return scope!;
  }

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) => false;
}
