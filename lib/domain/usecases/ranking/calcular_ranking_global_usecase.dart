import '../../../core/result/result.dart';
import '../../entities/ranking_entry.dart';
import '../../repositories/ranking_repository.dart';
import '../../utils/ranking_calculator.dart';

class CalcularRankingGlobalUseCase {
  CalcularRankingGlobalUseCase(this._rankingRepository);
  final RankingRepository _rankingRepository;

  Future<Result<List<RankingEntry>>> call() async {
    final dados = await _rankingRepository.carregarDados();
    return dados.fold(
      onSuccess: (d) => Result.success(
        RankingCalculator.calcular(pessoas: d.pessoas, avaliacoes: d.avaliacoes),
      ),
      onFailure: (failure) => Result.failure(failure),
    );
  }
}
