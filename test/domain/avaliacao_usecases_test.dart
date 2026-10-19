import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/core/result/failure.dart';

import '../helpers/fakes.dart';

void main() {
  late TestEnv env;
  late String pessoaId;

  setUp(() async {
    env = TestEnv();
    pessoaId = await env.cadastrar('criador');
  });

  group('registrar avaliação', () {
    test('exige usuário autenticado', () async {
      env.auth.loginComo(null);
      final result = await env.registrarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(3));
      expect(result.failureOrNull, isA<AuthFailure>());
    });

    test('grava quem avaliou, quem foi avaliado, notas, total e data', () async {
      env.auth.loginComo('u1');
      final result = await env.registrarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(4));
      expect(result.isSuccess, isTrue);

      final avaliacao =
          (await env.avaliacaoRepo.buscar(avaliadorUid: 'u1', pessoaId: pessoaId)).dataOrNull!;
      expect(avaliacao.avaliadorUid, 'u1');
      expect(avaliacao.pessoaId, pessoaId);
      expect(avaliacao.pontuacaoTotal, 60); // 15 * 4, calculado automaticamente
      expect(avaliacao.dataAvaliacao, DateTime(2026, 10, 17, 12));
      expect(avaliacao.notas['aura'], 4);
    });

    test('impede a autoavaliação', () async {
      final euId = await env.cadastrar('u1', nome: 'Eu Mesmo', souEu: true);

      final result = await env.registrarAvaliacao(pessoaId: euId, notas: notasUniformes(5));
      expect(result.failureOrNull, isA<ValidationFailure>());
      expect(result.failureOrNull!.message, contains('si próprio'));

      final salva = await env.avaliacaoRepo.buscar(avaliadorUid: 'u1', pessoaId: euId);
      expect(salva.dataOrNull, isNull);
    });

    test('outro usuário pode avaliar a mesma pessoa', () async {
      await env.cadastrar('u1', nome: 'Eu Mesmo', souEu: true);
      final euId = (await env.pessoaRepo.listar())
          .dataOrNull!
          .firstWhere((p) => p.usuarioUid == 'u1')
          .id!;

      env.auth.loginComo('u2');
      final result = await env.registrarAvaliacao(pessoaId: euId, notas: notasUniformes(5));
      expect(result.isSuccess, isTrue);
    });

    test('impede segunda avaliação do mesmo usuário para a mesma pessoa', () async {
      env.auth.loginComo('u1');
      await env.registrarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(3));

      final segunda = await env.registrarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(5));
      expect(segunda.failureOrNull, isA<ValidationFailure>());
    });

    test('impede notas inválidas e critérios faltando', () async {
      env.auth.loginComo('u1');

      final baixa = await env.registrarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(0));
      final alta = await env.registrarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(6));
      final faltando = await env.registrarAvaliacao(
        pessoaId: pessoaId,
        notas: notasUniformes(3)..remove('aura'),
      );

      expect(baixa.failureOrNull, isA<ValidationFailure>());
      expect(alta.failureOrNull, isA<ValidationFailure>());
      expect(faltando.failureOrNull, isA<ValidationFailure>());
      expect((await env.avaliacaoRepo.buscarPorAvaliador('u1')).dataOrNull, isEmpty);
    });

    test('pessoa inexistente', () async {
      env.auth.loginComo('u1');
      final result = await env.registrarAvaliacao(pessoaId: 'nao-existe', notas: notasUniformes(3));
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });
  });

  group('alterar avaliação', () {
    test('substitui a avaliação existente sem criar outra', () async {
      env.auth.loginComo('u1');
      await env.registrarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(2));

      final result = await env.alterarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(5));
      expect(result.isSuccess, isTrue);

      final todas = (await env.avaliacaoRepo.buscarPorAvaliador('u1')).dataOrNull!;
      expect(todas, hasLength(1));
      expect(todas.single.pontuacaoTotal, 75);
      expect(todas.single.dataAvaliacao, DateTime(2026, 10, 18, 9));
    });

    test('falha se o usuário ainda não avaliou a pessoa', () async {
      env.auth.loginComo('u1');
      final result = await env.alterarAvaliacao(pessoaId: pessoaId, notas: notasUniformes(5));
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });

    test('também impede autoavaliação', () async {
      final euId = await env.cadastrar('u1', nome: 'Eu Mesmo', souEu: true);
      final result = await env.alterarAvaliacao(pessoaId: euId, notas: notasUniformes(5));
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  test('verificar autoavaliação', () async {
    final euId = await env.cadastrar('u1', nome: 'Eu', souEu: true);
    final eu = (await env.pessoaRepo.buscarPorId(euId)).dataOrNull!;
    final outra = (await env.pessoaRepo.buscarPorId(pessoaId)).dataOrNull!;

    env.auth.loginComo('u1');
    expect(env.verificarAutoavaliacao(eu), isTrue);
    expect(env.verificarAutoavaliacao(outra), isFalse);

    env.auth.loginComo('u2');
    expect(env.verificarAutoavaliacao(eu), isFalse);
  });
}
