import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/domain/entities/avaliacao.dart';
import 'package:piramid_game_ifpr/domain/validators/avaliacao_validator.dart';
import 'package:piramid_game_ifpr/domain/validators/credenciais_validator.dart';
import 'package:piramid_game_ifpr/domain/validators/pessoa_validator.dart';

import '../helpers/fakes.dart';

Avaliacao _avaliacao(Map<String, int> notas, {String uid = 'u1', String pessoaId = 'p1'}) =>
    Avaliacao.criar(
      avaliadorUid: uid,
      pessoaId: pessoaId,
      notas: notas,
      dataAvaliacao: DateTime(2026, 1, 1),
    );

void main() {
  group('PessoaValidator', () {
    test('aceita pessoa válida', () {
      expect(PessoaValidator.validate(novaPessoa()), isNull);
    });

    test('rejeita nome vazio', () {
      expect(PessoaValidator.validate(novaPessoa(nome: '  ')), isNotNull);
    });

    test('rejeita curso e turma fora das opções', () {
      final base = novaPessoa();
      expect(PessoaValidator.validate(base.copyWith(curso: 'XYZ')), isNotNull);
      expect(PessoaValidator.validate(base.copyWith(turma: 1997)), isNotNull);
      expect(PessoaValidator.validate(base.copyWith(turma: 2027)), isNotNull);
      expect(PessoaValidator.validate(base.copyWith(turma: 1998)), isNull);
      expect(PessoaValidator.validate(base.copyWith(turma: 2026)), isNull);
    });

    test('rejeita data de nascimento no futuro', () {
      final futura = novaPessoa(nascimento: DateTime(2100));
      expect(PessoaValidator.validate(futura, agora: DateTime(2026)), isNotNull);
    });
  });

  group('AvaliacaoValidator', () {
    test('aceita 15 critérios com notas de 1 a 5', () {
      expect(AvaliacaoValidator.validate(_avaliacao(notasUniformes(3))), isNull);
    });

    test('rejeita nota abaixo de 1 e acima de 5', () {
      expect(AvaliacaoValidator.validate(_avaliacao(notasUniformes(0))), isNotNull);
      expect(AvaliacaoValidator.validate(_avaliacao(notasUniformes(6))), isNotNull);
    });

    test('rejeita critério faltando ou desconhecido', () {
      final faltando = notasUniformes(3)..remove('aura');
      expect(AvaliacaoValidator.validate(_avaliacao(faltando)), isNotNull);

      final desconhecido = notasUniformes(3)
        ..remove('aura')
        ..['inventado'] = 3;
      expect(AvaliacaoValidator.validate(_avaliacao(desconhecido)), isNotNull);
    });

    test('rejeita avaliação sem usuário autenticado', () {
      expect(AvaliacaoValidator.validate(_avaliacao(notasUniformes(3), uid: '')), isNotNull);
    });

    test('id é determinístico: usuário + pessoa', () {
      expect(_avaliacao(notasUniformes(3), uid: 'a', pessoaId: 'b').id, 'a_b');
    });
  });

  group('CredenciaisValidator', () {
    test('valida e-mail e tamanho mínimo da senha', () {
      expect(CredenciaisValidator.validar('a@b.com', '123456'), isNull);
      expect(CredenciaisValidator.validar('sem-arroba', '123456'), isNotNull);
      expect(CredenciaisValidator.validar('a@b.com', '123'), isNotNull);
      expect(CredenciaisValidator.validar('', ''), isNotNull);
    });
  });
}
