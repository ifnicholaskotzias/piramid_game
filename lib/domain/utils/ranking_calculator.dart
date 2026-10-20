import '../entities/avaliacao.dart';
import '../entities/pessoa.dart';
import '../entities/ranking_entry.dart';
import 'score_calculator.dart';

class RankingCalculator {
  RankingCalculator._();

  static List<RankingEntry> calcular({
    required List<Pessoa> pessoas,
    required List<Avaliacao> avaliacoes,
  }) {
    final pessoasPorId = {
      for (final p in pessoas)
        if (p.id != null) p.id!: p,
    };

    final somas = <String, int>{};
    final contagens = <String, int>{};

    for (final avaliacao in avaliacoes) {
      if (!pessoasPorId.containsKey(avaliacao.pessoaId)) continue;
      final total = ScoreCalculator.calculateTotalScore(avaliacao.notas);
      somas[avaliacao.pessoaId] = (somas[avaliacao.pessoaId] ?? 0) + total;
      contagens[avaliacao.pessoaId] = (contagens[avaliacao.pessoaId] ?? 0) + 1;
    }

    final entradas = <RankingEntry>[
      for (final id in somas.keys)
        RankingEntry(
          pessoa: pessoasPorId[id]!,
          pontuacao: somas[id]! / contagens[id]!,
          quantidadeAvaliacoes: contagens[id]!,
        ),
    ];

    entradas.sort((a, b) {
      final porPontuacao = b.pontuacao.compareTo(a.pontuacao);
      if (porPontuacao != 0) return porPontuacao;
      final porQuantidade = b.quantidadeAvaliacoes.compareTo(a.quantidadeAvaliacoes);
      if (porQuantidade != 0) return porQuantidade;
      return a.pessoa.nome.toLowerCase().compareTo(b.pessoa.nome.toLowerCase());
    });

    return entradas;
  }
}
