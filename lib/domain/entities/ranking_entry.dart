import 'pessoa.dart';

class RankingEntry {
  final Pessoa pessoa;

  final double pontuacao;
  final int quantidadeAvaliacoes;

  const RankingEntry({
    required this.pessoa,
    required this.pontuacao,
    required this.quantidadeAvaliacoes,
  });
}
