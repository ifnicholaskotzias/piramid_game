import '../../core/constants/app_courses.dart';
import '../../core/constants/app_years.dart';
import '../../core/result/failure.dart';
import '../entities/pessoa.dart';

class PessoaValidator {
  PessoaValidator._();

  static ValidationFailure? validate(Pessoa pessoa, {DateTime? agora}) {
    if (pessoa.nome.trim().isEmpty) {
      return const ValidationFailure('O nome da pessoa é obrigatório.');
    }

    if (!AppCourses.all.contains(pessoa.curso)) {
      return const ValidationFailure('Selecione um curso válido.');
    }

    if (pessoa.turma < AppYears.minYear || pessoa.turma > AppYears.maxYear) {
      return ValidationFailure(
        'A turma/ano deve estar entre ${AppYears.minYear} e ${AppYears.maxYear}.',
      );
    }

    if (pessoa.dataNascimento.isAfter(agora ?? DateTime.now())) {
      return const ValidationFailure('A data de nascimento não pode estar no futuro.');
    }

    return null;
  }
}
