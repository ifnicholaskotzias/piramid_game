import '../../core/result/result.dart';
import '../entities/usuario.dart';
import '../repositories/auth_repository.dart';
import '../usecases/auth/autenticar_email_senha_usecase.dart';
import '../usecases/auth/autenticar_google_usecase.dart';
import '../usecases/auth/cadastrar_usuario_usecase.dart';
import '../usecases/auth/obter_ultimo_email_usecase.dart';
import '../usecases/auth/realizar_logout_usecase.dart';
import '../usecases/auth/verificar_usuario_autenticado_usecase.dart';

class AuthFacade {
  AuthFacade({
    required AuthRepository authRepository,
    required CadastrarUsuarioUseCase cadastrarUsuario,
    required AutenticarEmailSenhaUseCase autenticarEmailSenha,
    required AutenticarGoogleUseCase autenticarGoogle,
    required VerificarUsuarioAutenticadoUseCase verificarUsuarioAutenticado,
    required RealizarLogoutUseCase realizarLogout,
    required ObterUltimoEmailUseCase obterUltimoEmail,
  })  : _authRepository = authRepository,
        _cadastrarUsuario = cadastrarUsuario,
        _autenticarEmailSenha = autenticarEmailSenha,
        _autenticarGoogle = autenticarGoogle,
        _verificarUsuarioAutenticado = verificarUsuarioAutenticado,
        _realizarLogout = realizarLogout,
        _obterUltimoEmail = obterUltimoEmail;

  final AuthRepository _authRepository;
  final CadastrarUsuarioUseCase _cadastrarUsuario;
  final AutenticarEmailSenhaUseCase _autenticarEmailSenha;
  final AutenticarGoogleUseCase _autenticarGoogle;
  final VerificarUsuarioAutenticadoUseCase _verificarUsuarioAutenticado;
  final RealizarLogoutUseCase _realizarLogout;
  final ObterUltimoEmailUseCase _obterUltimoEmail;

  Usuario? get usuarioAtual => _authRepository.usuarioAtual;

  Stream<Usuario?> get mudancasDeAutenticacao => _authRepository.mudancasDeAutenticacao;

  Future<Result<Usuario>> criarConta({required String email, required String senha}) =>
      _cadastrarUsuario(email: email, senha: senha);

  Future<Result<Usuario>> login({required String email, required String senha}) =>
      _autenticarEmailSenha(email: email, senha: senha);

  Future<Result<Usuario>> loginComGoogle() => _autenticarGoogle();

  Future<Result<Usuario?>> verificarAutenticacao() => _verificarUsuarioAutenticado();

  Future<Result<void>> logout() => _realizarLogout();

  Future<Result<String?>> ultimoEmail() => _obterUltimoEmail();
}
