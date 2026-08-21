import '../../core/constants/app_courses.dart';
import '../../core/constants/app_criteria.dart';
import '../../core/constants/app_years.dart';
import '../../core/result/failure.dart';
import '../entities/student.dart';

class StudentValidator {
  StudentValidator._();

  static ValidationFailure? validate(Student student) {
    if (student.name.trim().isEmpty) {
      return const ValidationFailure('O nome do aluno é obrigatório.');
    }

    if (!AppCourses.all.contains(student.course)) {
      return const ValidationFailure('Selecione um curso válido.');
    }

    if (student.classYear < AppYears.minYear || student.classYear > AppYears.maxYear) {
      return ValidationFailure(
        'A turma/ano deve estar entre ${AppYears.minYear} e ${AppYears.maxYear}.',
      );
    }

    if (student.ratings.length != AppCriteria.totalCriteria) {
      return ValidationFailure(
        'É necessário avaliar todos os ${AppCriteria.totalCriteria} critérios de popularidade.',
      );
    }

    final distinctKeys = student.ratings.map((r) => r.criterionKey).toSet();
    if (distinctKeys.length != AppCriteria.totalCriteria) {
      return const ValidationFailure('Existem critérios duplicados ou faltando na avaliação.');
    }

    for (final rating in student.ratings) {
      if (rating.score < AppCriteria.minStars || rating.score > AppCriteria.maxStars) {
        final criterionTitle = AppCriteria.byKey(rating.criterionKey).title;
        return ValidationFailure(
          'A nota do critério "$criterionTitle" deve estar entre '
          '${AppCriteria.minStars} e ${AppCriteria.maxStars} estrelas.',
        );
      }
    }

    return null;
  }
}
