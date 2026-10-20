import '../../core/constants/app_collections.dart';
import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/usuario_model.dart';
import '../services/auth_service.dart';
import '../services/document_database_service.dart';
import '../services/local_storage_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthService authService,
    required GoogleAuthService googleAuthService,
    required DocumentDatabaseService database,
    required LocalStorageService localStorage,
  })  : _authService = authService,
        _googleAuthService = googleAuthService,
        _database = database,
        _localStorage = localStorage;

  final AuthService _authService;
  final GoogleAuthService _googleAuthService;
  final DocumentDatabaseService _database;
  final LocalStorageService _localStorage;

  static const String _sessionUidKey = 'session_uid';
  static const String _sessionEmailKey = 'session_email';
  static const String _sessionNomeKey = 'session_nome';
  static const String _lastEmailKey = 'last_email';

  @override
  Usuario? get usuarioAtual {
    final account = _authService.currentAccount;
    return account == null ? null : UsuarioMapper.fromAccount(account);
  }

  @override
  Stream<Usuario?> get mudancasDeAutenticacao => _authService.authStateChanges
      .map((account) => account == null ? null : UsuarioMapper.fromAccount(account));

  @override
  Future<Result<Usuario>> cadastrar({required String email, required String senha}) {
    return _autenticar(() => _authService.createUserWithEmail(email: email, password: senha));
  }

  @override
  Future<Result<Usuario>> entrarComEmailSenha({required String email, required String senha}) {
    return _autenticar(() => _authService.signInWithEmail(email: email, password: senha));
  }

  @override
  Future<Result<Usuario>> entrarComGoogle() {
    return _autenticar(_googleAuthService.signIn);
  }

  @override
  Future<Result<Usuario?>> verificarAutenticacao() async {
    try {
      final account = await _authService.authStateChanges.first;
      if (account == null) return const Result.success(null);
      return Result.success(UsuarioMapper.fromAccount(account));
    } on AuthException catch (e) {
      return Result.failure(AuthFailure(e.message));
    } catch (e) {
      return Result.failure(AuthFailure('Erro ao verificar autenticação: $e'));
    }
  }

  @override
  Future<Result<void>> sair() async {
    try {
      await _authService.signOut();
      await _limparSessao();
      return const Result.success(null);
    } on AuthException catch (e) {
      return Result.failure(AuthFailure(e.message));
    } catch (e) {
      return Result.failure(AuthFailure('Erro ao sair: $e'));
    }
  }

  @override
  Future<Result<String?>> ultimoEmail() async {
    try {
      return Result.success(await _localStorage.getString(_lastEmailKey));
    } catch (e) {
      return Result.failure(LocalStorageFailure('Erro ao ler cache local: $e'));
    }
  }

  Future<Result<Usuario>> _autenticar(Future<AuthAccount> Function() acao) async {
    try {
      final account = await acao();
      final usuario = UsuarioMapper.fromAccount(account);
      await _sincronizarUsuarioRemoto(usuario);
      await _salvarSessao(usuario);
      return Result.success(usuario);
    } on AuthException catch (e) {
      return Result.failure(AuthFailure(e.message));
    } catch (e) {
      return Result.failure(AuthFailure('Erro ao autenticar: $e'));
    }
  }

  Future<void> _sincronizarUsuarioRemoto(Usuario usuario) async {
    try {
      await _database.setDocument(
        AppCollections.usuarios,
        usuario.uid,
        UsuarioMapper.toMap(usuario),
      );
    } on DatabaseException {
    }
  }

  Future<void> _salvarSessao(Usuario usuario) async {
    try {
      await _localStorage.setString(_sessionUidKey, usuario.uid);
      await _localStorage.setString(_sessionEmailKey, usuario.email);
      await _localStorage.setString(_sessionNomeKey, usuario.nome);
      await _localStorage.setString(_lastEmailKey, usuario.email);
    } catch (_) {
    }
  }

  Future<void> _limparSessao() async {
    try {
      await _localStorage.remove(_sessionUidKey);
      await _localStorage.remove(_sessionEmailKey);
      await _localStorage.remove(_sessionNomeKey);
    } catch (_) {
    }
  }
}
