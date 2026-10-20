import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../entities/ranking_entry.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/ranking_repository.dart';
import '../../utils/ranking_calculator.dart';

class CalcularRankingPessoalUseCase {
  CalcularRankingPessoalUseCase(this._rankingRepository, this._authRepository);
  final RankingRepository _rankingRepository;
  final AuthRepository _authRepository;

  Future<Result<List<RankingEntry>>> call() async {
    final usuario = _authRepository.usuarioAtual;
    if (usuario == null) {
      return const Result.failure(AuthFailure('Faça login para ver o ranking pessoal.'));
    }

    final dados = await _rankingRepository.carregarDados(avaliadorUid: usuario.uid);
    return dados.fold(
      onSuccess: (d) => Result.success(
        RankingCalculator.calcular(pessoas: d.pessoas, avaliacoes: d.avaliacoes),
      ),
      onFailure: (failure) => Result.failure(failure),
    );
  }
}
