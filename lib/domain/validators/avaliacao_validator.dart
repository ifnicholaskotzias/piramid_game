import '../../core/constants/app_criteria.dart';
import '../../core/result/failure.dart';
import '../entities/avaliacao.dart';

class AvaliacaoValidator {
  AvaliacaoValidator._();

  static ValidationFailure? validate(Avaliacao avaliacao) {
    if (avaliacao.avaliadorUid.trim().isEmpty) {
      return const ValidationFailure('A avaliação precisa de um usuário autenticado.');
    }

    if (avaliacao.pessoaId.trim().isEmpty) {
      return const ValidationFailure('A avaliação precisa identificar a pessoa avaliada.');
    }

    final chaves = avaliacao.notas.keys.toSet();
    final invalidas = chaves.where((k) => !AppCriteria.isValidKey(k));
    if (invalidas.isNotEmpty) {
      return ValidationFailure('Critério inválido: ${invalidas.first}.');
    }

    if (chaves.length != AppCriteria.totalCriteria) {
      return const ValidationFailure(
        'É necessário avaliar todos os ${AppCriteria.totalCriteria} critérios de popularidade.',
      );
    }

    for (final entry in avaliacao.notas.entries) {
      if (entry.value < AppCriteria.minStars || entry.value > AppCriteria.maxStars) {
        final titulo = AppCriteria.byKey(entry.key).title;
        return ValidationFailure(
          'A nota do critério "$titulo" deve estar entre '
          '${AppCriteria.minStars} e ${AppCriteria.maxStars} estrelas.',
        );
      }
    }

    return null;
  }
}
