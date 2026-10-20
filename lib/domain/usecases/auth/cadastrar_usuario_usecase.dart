import '../../../core/result/result.dart';
import '../../entities/usuario.dart';
import '../../repositories/auth_repository.dart';
import '../../validators/credenciais_validator.dart';

class CadastrarUsuarioUseCase {
  CadastrarUsuarioUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<Usuario>> call({required String email, required String senha}) async {
    final erro = CredenciaisValidator.validar(email, senha);
    if (erro != null) return Result.failure(erro);
    return _repository.cadastrar(email: email.trim(), senha: senha);
  }
}
