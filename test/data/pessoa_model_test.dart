import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/data/models/pessoa_model.dart';
import 'package:piramid_game_ifpr/domain/entities/pessoa.dart';

void main() {
  test('PessoaMapper persists and restores the profile photo URL', () {
    final pessoa = Pessoa(
      id: 'pessoa-1',
      nome: 'Ana',
      curso: 'Informática',
      turma: 2025,
      dataNascimento: DateTime(2007, 4, 12),
      criadoPor: 'usuario-1',
      fotoUrl: 'https://storage.example/avatar.jpg',
    );

    final restaurada = PessoaMapper.fromMap(
      'pessoa-1',
      PessoaMapper.toMap(pessoa),
    );

    expect(restaurada.fotoUrl, pessoa.fotoUrl);
    expect(restaurada.nome, pessoa.nome);
  });

  test('PessoaMapper accepts people saved before photo URLs were added', () {
    final pessoa = PessoaMapper.fromMap('pessoa-1', {
      'nome': 'Ana',
      'curso': 'Informática',
      'turma': 2025,
      'dataNascimento': DateTime(2007, 4, 12),
      'criadoPor': 'usuario-1',
    });

    expect(pessoa.fotoUrl, isNull);
  });
}
