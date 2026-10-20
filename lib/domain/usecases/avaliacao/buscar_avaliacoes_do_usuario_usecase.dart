import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../entities/avaliacao.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/avaliacao_repository.dart';

class BuscarAvaliacoesDoUsuarioUseCase {
  BuscarAvaliacoesDoUsuarioUseCase(this._avaliacaoRepository, this._authRepository);
  final AvaliacaoRepository _avaliacaoRepository;
  final AuthRepository _authRepository;

  Future<Result<List<Avaliacao>>> call() async {
    final usuario = _authRepository.usuarioAtual;
    if (usuario == null) {
      return const Result.failure(AuthFailure('Faça login para consultar.'));
    }
    return _avaliacaoRepository.buscarPorAvaliador(usuario.uid);
  }
}
