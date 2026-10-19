import '../../core/result/result.dart';
import '../entities/ranking_entry.dart';
import '../usecases/ranking/calcular_ranking_global_usecase.dart';
import '../usecases/ranking/calcular_ranking_pessoal_usecase.dart';

class RankingFacade {
  RankingFacade({
    required CalcularRankingPessoalUseCase calcularRankingPessoal,
    required CalcularRankingGlobalUseCase calcularRankingGlobal,
  })  : _calcularRankingPessoal = calcularRankingPessoal,
        _calcularRankingGlobal = calcularRankingGlobal;

  final CalcularRankingPessoalUseCase _calcularRankingPessoal;
  final CalcularRankingGlobalUseCase _calcularRankingGlobal;

  Future<Result<List<RankingEntry>>> gerarRankingPessoal() => _calcularRankingPessoal();

  Future<Result<List<RankingEntry>>> gerarRankingGlobal() => _calcularRankingGlobal();
}
