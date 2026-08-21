import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/core/constants/app_criteria.dart';
import 'package:piramid_game_ifpr/domain/entities/student.dart';
import 'package:piramid_game_ifpr/domain/entities/student_rating.dart';
import 'package:piramid_game_ifpr/domain/validators/student_validator.dart';

Student _buildStudent({
  String name = 'Aluno Teste',
  String course = 'INFO',
  int classYear = 2024,
  List<StudentRating>? ratings,
}) {
  return Student(
    name: name,
    course: course,
    classYear: classYear,
    birthDate: DateTime(2005, 1, 1),
    ratings: ratings ??
        [for (final c in AppCriteria.all) StudentRating(criterionKey: c.key, score: 3)],
    totalScore: 45,
  );
}

void main() {
  group('StudentValidator', () {
    test('aluno válido não retorna erro', () {
      expect(StudentValidator.validate(_buildStudent()), isNull);
    });

    test('nome vazio é inválido', () {
      final error = StudentValidator.validate(_buildStudent(name: '   '));
      expect(error, isNotNull);
    });

    test('curso fora da lista pré-definida é inválido', () {
      final error = StudentValidator.validate(_buildStudent(course: 'INEXISTENTE'));
      expect(error, isNotNull);
    });

    test('turma/ano fora do intervalo 1998-2026 é inválida', () {
      final error = StudentValidator.validate(_buildStudent(classYear: 1997));
      expect(error, isNotNull);
      final error2 = StudentValidator.validate(_buildStudent(classYear: 2027));
      expect(error2, isNotNull);
    });

    test('turma/ano nos limites 1998 e 2026 é válida', () {
      expect(StudentValidator.validate(_buildStudent(classYear: 1998)), isNull);
      expect(StudentValidator.validate(_buildStudent(classYear: 2026)), isNull);
    });

    test('quantidade de critérios diferente de 15 é inválida', () {
      final ratings = [StudentRating(criterionKey: AppCriteria.all.first.key, score: 3)];
      final error = StudentValidator.validate(_buildStudent(ratings: ratings));
      expect(error, isNotNull);
    });

    test('critérios duplicados são inválidos mesmo com 15 itens', () {
      final key = AppCriteria.all.first.key;
      final ratings = List.generate(15, (_) => StudentRating(criterionKey: key, score: 3));
      final error = StudentValidator.validate(_buildStudent(ratings: ratings));
      expect(error, isNotNull);
    });

    test('nota abaixo de 1 estrela é inválida', () {
      final ratings = [
        for (final c in AppCriteria.all) StudentRating(criterionKey: c.key, score: 3),
      ];
      ratings[0] = StudentRating(criterionKey: ratings[0].criterionKey, score: 0);
      final error = StudentValidator.validate(_buildStudent(ratings: ratings));
      expect(error, isNotNull);
    });

    test('nota acima de 5 estrelas é inválida', () {
      final ratings = [
        for (final c in AppCriteria.all) StudentRating(criterionKey: c.key, score: 3),
      ];
      ratings[0] = StudentRating(criterionKey: ratings[0].criterionKey, score: 6);
      final error = StudentValidator.validate(_buildStudent(ratings: ratings));
      expect(error, isNotNull);
    });
  });
}
