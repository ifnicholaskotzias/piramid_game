import '../../entities/pessoa.dart';
import '../../repositories/auth_repository.dart';

class VerificarAutoavaliacaoUseCase {
  VerificarAutoavaliacaoUseCase(this._authRepository);
  final AuthRepository _authRepository;

  bool call(Pessoa pessoa) {
    final uid = _authRepository.usuarioAtual?.uid;
    return uid != null && pessoa.usuarioUid == uid;
  }
}
