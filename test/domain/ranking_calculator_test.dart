import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/domain/entities/avaliacao.dart';
import 'package:piramid_game_ifpr/domain/entities/pessoa.dart';
import 'package:piramid_game_ifpr/domain/utils/ranking_calculator.dart';

import '../helpers/fakes.dart';

Pessoa _pessoa(String id, String nome) => novaPessoa(nome: nome).copyWith(id: id);

Avaliacao _av(String uid, String pessoaId, int total) {
  final notas = notasUniformes(1);
  var restante = total - 15;
  for (final k in notas.keys.toList()) {
    final extra = restante.clamp(0, 4);
    notas[k] = 1 + extra;
    restante -= extra;
  }
  return Avaliacao.criar(
    avaliadorUid: uid,
    pessoaId: pessoaId,
    notas: notas,
    dataAvaliacao: DateTime(2026, 1, 1),
  );
}

void main() {
  test('exemplo da especificação: (60 + 70 + 65) / 3 = 65', () {
    final ranking = RankingCalculator.calcular(
      pessoas: [_pessoa('ana', 'Ana')],
      avaliacoes: [_av('u1', 'ana', 60), _av('u2', 'ana', 70), _av('u3', 'ana', 65)],
    );

    expect(ranking, hasLength(1));
    expect(ranking.first.pontuacao, 65);
    expect(ranking.first.quantidadeAvaliacoes, 3);
  });

  test('ordena da maior média para a menor', () {
    final ranking = RankingCalculator.calcular(
      pessoas: [_pessoa('a', 'Ana'), _pessoa('b', 'Bia'), _pessoa('c', 'Caio')],
      avaliacoes: [_av('u', 'a', 54), _av('u', 'b', 68), _av('u', 'c', 58)],
    );

    expect(ranking.map((e) => e.pessoa.nome), ['Bia', 'Caio', 'Ana']);
  });

  test('desempata por quantidade de avaliações e depois por nome', () {
    final ranking = RankingCalculator.calcular(
      pessoas: [_pessoa('a', 'Zeca'), _pessoa('b', 'Ana'), _pessoa('c', 'Bia')],
      avaliacoes: [
        _av('u1', 'a', 60),
        _av('u2', 'a', 60),
        _av('u1', 'b', 60),
        _av('u1', 'c', 60),
      ],
    );

    expect(ranking.map((e) => e.pessoa.nome), ['Zeca', 'Ana', 'Bia']);
  });

  test('ignora pessoas sem avaliação e avaliações de pessoas removidas', () {
    final ranking = RankingCalculator.calcular(
      pessoas: [_pessoa('a', 'Ana'), _pessoa('b', 'Sem avaliação')],
      avaliacoes: [_av('u', 'a', 50), _av('u', 'removida', 70)],
    );

    expect(ranking.map((e) => e.pessoa.nome), ['Ana']);
  });
}
