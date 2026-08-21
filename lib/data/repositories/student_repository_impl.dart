import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/entities/student.dart';
import '../../domain/repositories/student_repository.dart';
import '../models/student_model.dart';
import '../models/student_rating_model.dart';
import '../services/local_database_service.dart';
import '../services/sqflite_database_service.dart' show DatabaseException;

class StudentRepositoryImpl implements StudentRepository {
  StudentRepositoryImpl(this._databaseService);

  final LocalDatabaseService _databaseService;

  @override
  Future<Result<List<Student>>> getAllStudents() async {
    try {
      final studentRows = await _databaseService.getAllStudents();
      final students = <Student>[];
      for (final row in studentRows) {
        final ratingRows = await _databaseService.getRatingsByStudentId(row['id'] as int);
        final ratings = ratingRows.map(StudentRatingMapper.fromMap).toList();
        students.add(StudentMapper.fromMap(row, ratings));
      }
      return Result.success(students);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao buscar alunos: $e'));
    }
  }

  @override
  Future<Result<Student>> getStudentById(int id) async {
    try {
      final row = await _databaseService.getStudentById(id);
      if (row == null) {
        return const Result.failure(NotFoundFailure('Aluno não encontrado.'));
      }
      final ratingRows = await _databaseService.getRatingsByStudentId(id);
      final ratings = ratingRows.map(StudentRatingMapper.fromMap).toList();
      return Result.success(StudentMapper.fromMap(row, ratings));
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao buscar aluno: $e'));
    }
  }

  @override
  Future<Result<int>> createStudent(Student student) async {
    try {
      final studentMap = StudentMapper.toMap(student)..remove('id');
      final ratingMaps = student.ratings
          .map((r) => StudentRatingMapper.toMap(r)
            ..remove('id')
            ..remove('student_id'))
          .toList();

      final id = await _databaseService.insertStudentWithRatings(
        studentMap: studentMap,
        ratingMaps: ratingMaps,
      );
      return Result.success(id);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao cadastrar aluno: $e'));
    }
  }

  @override
  Future<Result<void>> updateStudent(Student student) async {
    if (student.id == null) {
      return const Result.failure(
        ValidationFailure('Aluno sem identificador não pode ser atualizado.'),
      );
    }
    try {
      final studentMap = StudentMapper.toMap(student)..remove('id');
      final ratingMaps = student.ratings
          .map((r) => StudentRatingMapper.toMap(r)
            ..remove('id')
            ..remove('student_id'))
          .toList();

      await _databaseService.updateStudentWithRatings(
        studentId: student.id!,
        studentMap: studentMap,
        ratingMaps: ratingMaps,
      );
      return const Result.success(null);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao atualizar aluno: $e'));
    }
  }

  @override
  Future<Result<void>> deleteStudent(int id) async {
    try {
      await _databaseService.deleteStudent(id);
      return const Result.success(null);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao remover aluno: $e'));
    }
  }
}
