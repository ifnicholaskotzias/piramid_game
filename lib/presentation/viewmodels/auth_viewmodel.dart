import 'dart:async';

import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/facade/auth_facade.dart';

typedef Credenciais = ({String email, String senha});

class AuthViewModel {
  AuthViewModel(this._facade) {
    verificarAutenticacaoCommand = Command0<Usuario?>(_verificarAutenticacao);
    loginCommand = Command1<Usuario, Credenciais>(_login);
    cadastrarUsuarioCommand = Command1<Usuario, Credenciais>(_cadastrarUsuario);
    loginGoogleCommand = Command0<Usuario>(_loginGoogle);
    logoutCommand = Command0<void>(_logout);
    carregarUltimoEmailCommand = Command0<String?>(_carregarUltimoEmail);

    _subscription = _facade.mudancasDeAutenticacao.listen((u) => usuario.value = u);
  }

  final AuthFacade _facade;
  StreamSubscription<Usuario?>? _subscription;

  late final Signal<Usuario?> usuario = signal<Usuario?>(_facade.usuarioAtual);

  bool get autenticado => usuario.value != null;

  late final Command0<Usuario?> verificarAutenticacaoCommand;
  late final Command1<Usuario, Credenciais> loginCommand;
  late final Command1<Usuario, Credenciais> cadastrarUsuarioCommand;
  late final Command0<Usuario> loginGoogleCommand;
  late final Command0<void> logoutCommand;
  late final Command0<String?> carregarUltimoEmailCommand;

  Future<Result<Usuario?>> _verificarAutenticacao() async {
    final result = await _facade.verificarAutenticacao();
    result.fold(
      onSuccess: (u) => usuario.value = u,
      onFailure: (_) => usuario.value = null,
    );
    return result;
  }

  Future<Result<Usuario>> _login(Credenciais c) async {
    final result = await _facade.login(email: c.email, senha: c.senha);
    result.fold(onSuccess: (u) => usuario.value = u, onFailure: (_) {});
    return result;
  }

  Future<Result<Usuario>> _cadastrarUsuario(Credenciais c) async {
    final result = await _facade.criarConta(email: c.email, senha: c.senha);
    result.fold(onSuccess: (u) => usuario.value = u, onFailure: (_) {});
    return result;
  }

  Future<Result<Usuario>> _loginGoogle() async {
    final result = await _facade.loginComGoogle();
    result.fold(onSuccess: (u) => usuario.value = u, onFailure: (_) {});
    return result;
  }

  Future<Result<void>> _logout() async {
    final result = await _facade.logout();
    if (result.isSuccess) usuario.value = null;
    return result;
  }

  Future<Result<String?>> _carregarUltimoEmail() => _facade.ultimoEmail();

  void dispose() {
    _subscription?.cancel();
  }
}
