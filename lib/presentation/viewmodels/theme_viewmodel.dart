import 'package:flutter/material.dart';
import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/facade/tema_facade.dart';

class ThemeViewModel {
  ThemeViewModel(this._facade) {
    carregarTemaCommand = Command0<bool>(_carregarTema);
    alternarTemaCommand = Command1<void, bool>(_alternarTema);
  }

  final TemaFacade _facade;

  final Signal<bool> isDarkMode = signal(false);

  late final Command0<bool> carregarTemaCommand;
  late final Command1<void, bool> alternarTemaCommand;

  ThemeMode get themeMode => isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  Future<Result<bool>> _carregarTema() async {
    final result = await _facade.carregarTemaEscuro();
    result.fold(
      onSuccess: (escuro) => isDarkMode.value = escuro,
      onFailure: (_) => isDarkMode.value = false,
    );
    return result;
  }

  Future<Result<void>> _alternarTema(bool escuro) async {
    isDarkMode.value = escuro;
    return _facade.alterarTema(escuro: escuro);
  }
}
