import '../../core/result/result.dart';
import '../entities/usuario.dart';

abstract class AuthRepository {
  Usuario? get usuarioAtual;

  Stream<Usuario?> get mudancasDeAutenticacao;

  Future<Result<Usuario>> cadastrar({required String email, required String senha});

  Future<Result<Usuario>> entrarComEmailSenha({required String email, required String senha});

  Future<Result<Usuario>> entrarComGoogle();

  Future<Result<Usuario?>> verificarAutenticacao();

  Future<Result<void>> sair();

  Future<Result<String?>> ultimoEmail();
}
