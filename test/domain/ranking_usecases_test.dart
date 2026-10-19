import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/core/result/failure.dart';

import '../helpers/fakes.dart';

void main() {
  late TestEnv env;
  late String ana;
  late String bia;

  setUp(() async {
    env = TestEnv();
    ana = await env.cadastrar('criador', nome: 'Ana');
    bia = await env.cadastrar('criador', nome: 'Bia');

    env.auth.loginComo('u1');
    await env.registrarAvaliacao(pessoaId: ana, notas: notasUniformes(4));
    await env.registrarAvaliacao(pessoaId: bia, notas: notasUniformes(3));

    env.auth.loginComo('u2');
    await env.registrarAvaliacao(pessoaId: ana, notas: notasUniformes(2));
    await env.registrarAvaliacao(pessoaId: bia, notas: notasUniformes(5));
  });

  test('ranking pessoal usa apenas as avaliações do usuário autenticado', () async {
    env.auth.loginComo('u1');
    final u1 = (await env.rankingPessoal()).dataOrNull!;
    expect(u1.map((e) => e.pessoa.nome), ['Ana', 'Bia']);
    expect(u1.map((e) => e.pontuacao), [60, 45]);
    expect(u1.every((e) => e.quantidadeAvaliacoes == 1), isTrue);

    env.auth.loginComo('u2');
    final u2 = (await env.rankingPessoal()).dataOrNull!;
    expect(u2.map((e) => e.pessoa.nome), ['Bia', 'Ana']);
    expect(u2.map((e) => e.pontuacao), [75, 30]);
  });

  test('ranking pessoal exige autenticação', () async {
    env.auth.loginComo(null);
    expect((await env.rankingPessoal()).failureOrNull, isA<AuthFailure>());
  });

  test('ranking global usa a média das avaliações de todos os usuários', () async {
    final global = (await env.rankingGlobal()).dataOrNull!;

    expect(global.map((e) => e.pessoa.nome), ['Bia', 'Ana']);
    expect(global.map((e) => e.pontuacao), [60, 45]);
    expect(global.map((e) => e.quantidadeAvaliacoes), [2, 2]);
  });

  test('alterar avaliação muda os rankings sem duplicar contagem', () async {
    env.auth.loginComo('u2');
    await env.alterarAvaliacao(pessoaId: ana, notas: notasUniformes(5)); // 75

    final global = (await env.rankingGlobal()).dataOrNull!;
    final anaEntry = global.firstWhere((e) => e.pessoa.nome == 'Ana');
    expect(anaEntry.quantidadeAvaliacoes, 2);
    expect(anaEntry.pontuacao, (60 + 75) / 2);
  });
}
