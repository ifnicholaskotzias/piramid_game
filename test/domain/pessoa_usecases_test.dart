import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/core/result/failure.dart';

import '../helpers/fakes.dart';

void main() {
  late TestEnv env;

  setUp(() => env = TestEnv());

  group('cadastrar pessoa', () {
    test('exige usuário autenticado', () async {
      env.auth.loginComo(null);
      final result = await env.cadastrarPessoa(novaPessoa());
      expect(result.failureOrNull, isA<AuthFailure>());
    });

    test('grava no banco com criadoPor = usuário autenticado', () async {
      final id = await env.cadastrar('u1');
      final pessoa = (await env.pessoaRepo.buscarPorId(id)).dataOrNull!;
      expect(pessoa.criadoPor, 'u1');
      expect(pessoa.usuarioUid, isNull);
    });

    test('"sou eu" vincula a pessoa ao usuário e só permite um vínculo', () async {
      final id = await env.cadastrar('u1', souEu: true);
      final pessoa = (await env.pessoaRepo.buscarPorId(id)).dataOrNull!;
      expect(pessoa.usuarioUid, 'u1');

      final segundo = await env.cadastrarPessoa(novaPessoa(nome: 'Outra'), souEu: true);
      expect(segundo.failureOrNull, isA<ValidationFailure>());
    });

    test('valida os dados', () async {
      env.auth.loginComo('u1');
      final result = await env.cadastrarPessoa(novaPessoa(nome: ''));
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('alterar e remover pessoa', () {
    test('o criador pode alterar', () async {
      final id = await env.cadastrar('u1');
      final pessoa = (await env.pessoaRepo.buscarPorId(id)).dataOrNull!;

      final result = await env.alterarPessoa(pessoa.copyWith(nome: 'Novo Nome'));
      expect(result.isSuccess, isTrue);
      expect((await env.pessoaRepo.buscarPorId(id)).dataOrNull!.nome, 'Novo Nome');
    });

    test('outro usuário não pode alterar nem remover', () async {
      final id = await env.cadastrar('u1');
      final pessoa = (await env.pessoaRepo.buscarPorId(id)).dataOrNull!;

      env.auth.loginComo('u2');
      expect((await env.alterarPessoa(pessoa.copyWith(nome: 'X'))).failureOrNull,
          isA<PermissionFailure>());
      expect((await env.removerPessoa(id)).failureOrNull, isA<PermissionFailure>());
      expect((await env.pessoaRepo.buscarPorId(id)).isSuccess, isTrue);
    });

    test('remover apaga a pessoa e as avaliações recebidas', () async {
      final id = await env.cadastrar('u1');
      env.auth.loginComo('u2');
      await env.registrarAvaliacao(pessoaId: id, notas: notasUniformes(4));

      env.auth.loginComo('u1');
      final result = await env.removerPessoa(id);
      expect(result.isSuccess, isTrue);

      expect((await env.pessoaRepo.buscarPorId(id)).failureOrNull, isA<NotFoundFailure>());
      final avaliacoes = await env.avaliacaoRepo.buscarPorAvaliador('u2');
      expect(avaliacoes.dataOrNull, isEmpty);
    });
  });
}
