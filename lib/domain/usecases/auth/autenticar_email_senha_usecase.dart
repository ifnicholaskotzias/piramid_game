import '../../../core/result/result.dart';
import '../../entities/usuario.dart';
import '../../repositories/auth_repository.dart';
import '../../validators/credenciais_validator.dart';

class AutenticarEmailSenhaUseCase {
  AutenticarEmailSenhaUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<Usuario>> call({required String email, required String senha}) async {
    final erro = CredenciaisValidator.validarEmail(email) ??
        (senha.isEmpty ? CredenciaisValidator.validarSenha(senha) : null);
    if (erro != null) return Result.failure(erro);
    return _repository.entrarComEmailSenha(email: email.trim(), senha: senha);
  }
}
