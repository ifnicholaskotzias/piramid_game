import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:piramid_game_ifpr/data/repositories/settings_repository_impl.dart';
import 'package:piramid_game_ifpr/data/repositories/student_repository_impl.dart';
import 'package:piramid_game_ifpr/data/services/sqflite_database_service.dart';
import 'package:piramid_game_ifpr/domain/entities/student.dart';
import 'package:piramid_game_ifpr/domain/entities/student_rating.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late SqfliteDatabaseService service;
  late StudentRepositoryImpl studentRepository;
  late SettingsRepositoryImpl settingsRepository;

  setUp(() async {
    service = SqfliteDatabaseService(customPath: inMemoryDatabasePath);
    await service.init();
    studentRepository = StudentRepositoryImpl(service);
    settingsRepository = SettingsRepositoryImpl(service);
  });

  Student buildStudent({String name = 'João Pedro'}) => Student(
        name: name,
        course: 'MEC',
        classYear: 2023,
        nickname: 'JP',
        birthDate: DateTime(2006, 5, 10),
        ratings: [
          for (var i = 0; i < 15; i++)
            StudentRating(criterionKey: 'criterio_$i', score: (i % 5) + 1),
        ],
        totalScore: 0,
      );

  group('SqfliteDatabaseService + StudentRepositoryImpl', () {
    test('cadastra um aluno e recupera com as 15 notas persistidas', () async {
      final base = buildStudent();
      final totalScore = base.ratings.fold<int>(0, (sum, r) => sum + r.score);
      final student = base.copyWith(totalScore: totalScore);

      final createResult = await studentRepository.createStudent(student);
      expect(createResult.isSuccess, isTrue);

      final listResult = await studentRepository.getAllStudents();
      expect(listResult.isSuccess, isTrue);
      expect(listResult.dataOrNull!.length, 1);

      final fetched = listResult.dataOrNull!.first;
      expect(fetched.name, 'João Pedro');
      expect(fetched.nickname, 'JP');
      expect(fetched.ratings.length, 15);
      expect(fetched.totalScore, totalScore);
      expect(fetched.birthDate, DateTime(2006, 5, 10));
    });

    test('impede duas notas do mesmo critério para o mesmo aluno (restrição de unicidade)',
        () async {
      final student = buildStudent();
      final createResult = await studentRepository.createStudent(
        student.copyWith(totalScore: 45),
      );
      final id = createResult.dataOrNull!;

      final duplicateResult = await studentRepository.updateStudent(
        student.copyWith(
          id: id,
          ratings: [
            const StudentRating(criterionKey: 'criterio_0', score: 5),
            const StudentRating(criterionKey: 'criterio_0', score: 3),
          ],
        ),
      );

      expect(duplicateResult.isFailure, isTrue);
    });

    test('atualizar aluno substitui integralmente as avaliações anteriores', () async {
      final student = buildStudent();
      final createResult = await studentRepository.createStudent(
        student.copyWith(totalScore: 45),
      );
      final id = createResult.dataOrNull!;

      final updated = student.copyWith(
        id: id,
        name: 'João Pedro Atualizado',
        ratings: [
          for (var i = 0; i < 15; i++) StudentRating(criterionKey: 'criterio_$i', score: 5),
        ],
        totalScore: 75,
      );

      final updateResult = await studentRepository.updateStudent(updated);
      expect(updateResult.isSuccess, isTrue);

      final fetchedResult = await studentRepository.getStudentById(id);
      final fetched = fetchedResult.dataOrNull!;
      expect(fetched.name, 'João Pedro Atualizado');
      expect(fetched.totalScore, 75);
      expect(fetched.ratings.length, 15);
      expect(fetched.ratings.every((r) => r.score == 5), isTrue);
    });

    test('remover aluno também remove as avaliações relacionadas (cascata)', () async {
      final student = buildStudent();
      final createResult = await studentRepository.createStudent(
        student.copyWith(totalScore: 45),
      );
      final id = createResult.dataOrNull!;

      final deleteResult = await studentRepository.deleteStudent(id);
      expect(deleteResult.isSuccess, isTrue);

      final fetchedResult = await studentRepository.getStudentById(id);
      expect(fetchedResult.isFailure, isTrue);

      final remainingRatings = await service.getRatingsByStudentId(id);
      expect(remainingRatings, isEmpty);
    });

    test('buscar aluno inexistente retorna falha (NotFoundFailure)', () async {
      final result = await studentRepository.getStudentById(999);
      expect(result.isFailure, isTrue);
    });

    test('banco vazio retorna lista vazia de alunos', () async {
      final result = await studentRepository.getAllStudents();
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, isEmpty);
    });

    test('persiste e recupera configuração de tema em app_settings', () async {
      final setResult = await settingsRepository.setSetting('app_theme_mode', 'dark');
      expect(setResult.isSuccess, isTrue);

      final getResult = await settingsRepository.getSetting('app_theme_mode');
      expect(getResult.isSuccess, isTrue);
      expect(getResult.dataOrNull, 'dark');
    });

    test('configuração inexistente retorna sucesso com valor nulo', () async {
      final result = await settingsRepository.getSetting('chave_inexistente');
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, isNull);
    });
  });
}
