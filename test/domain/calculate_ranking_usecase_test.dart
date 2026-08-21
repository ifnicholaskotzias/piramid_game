import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/core/result/result.dart';
import 'package:piramid_game_ifpr/domain/entities/student.dart';
import 'package:piramid_game_ifpr/domain/repositories/student_repository.dart';
import 'package:piramid_game_ifpr/domain/usecases/calculate_ranking_usecase.dart';

class _FakeStudentRepository implements StudentRepository {
  _FakeStudentRepository(this._students);
  final List<Student> _students;

  @override
  Future<Result<int>> createStudent(Student student) async => const Result.success(1);

  @override
  Future<Result<void>> deleteStudent(int id) async => const Result.success(null);

  @override
  Future<Result<List<Student>>> getAllStudents() async => Result.success(_students);

  @override
  Future<Result<Student>> getStudentById(int id) async => Result.success(_students.first);

  @override
  Future<Result<void>> updateStudent(Student student) async => const Result.success(null);
}

Student _student(String name, int score) => Student(
      id: name.hashCode,
      name: name,
      course: 'INFO',
      classYear: 2024,
      birthDate: DateTime(2005, 1, 1),
      ratings: const [],
      totalScore: score,
    );

void main() {
  test('ranking ordena por Nível Lenda decrescente', () async {
    final repository = _FakeStudentRepository([
      _student('Ana Clara', 68),
      _student('João Pedro', 58),
      _student('Maria Eduarda', 54),
    ]);
    final useCase = CalculateRankingUseCase(repository);

    final result = await useCase();

    expect(result.isSuccess, isTrue);
    expect(
      result.dataOrNull!.map((s) => s.name).toList(),
      ['Ana Clara', 'João Pedro', 'Maria Eduarda'],
    );
  });

  test('em caso de empate, desempata por nome em ordem alfabética', () async {
    final repository = _FakeStudentRepository([
      _student('Beatriz', 50),
      _student('Ana', 50),
      _student('Carlos', 70),
    ]);
    final useCase = CalculateRankingUseCase(repository);

    final result = await useCase();

    expect(
      result.dataOrNull!.map((s) => s.name).toList(),
      ['Carlos', 'Ana', 'Beatriz'],
    );
  });
}
