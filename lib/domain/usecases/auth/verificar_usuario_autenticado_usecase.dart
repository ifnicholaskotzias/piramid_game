import '../../../core/result/result.dart';
import '../../entities/usuario.dart';
import '../../repositories/auth_repository.dart';

class VerificarUsuarioAutenticadoUseCase {
  VerificarUsuarioAutenticadoUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<Usuario?>> call() => _repository.verificarAutenticacao();
}
