import '../../core/result/result.dart';
import '../entities/avaliacao.dart';
import '../entities/pessoa.dart';

class DadosRanking {
  final List<Pessoa> pessoas;
  final List<Avaliacao> avaliacoes;

  const DadosRanking({required this.pessoas, required this.avaliacoes});
}

abstract class RankingRepository {
  Future<Result<DadosRanking>> carregarDados({String? avaliadorUid});
}
