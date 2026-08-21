import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../entities/student.dart';
import '../repositories/student_repository.dart';
import '../utils/score_calculator.dart';
import '../validators/student_validator.dart';

class UpdateStudentUseCase {
  UpdateStudentUseCase(this._repository);
  final StudentRepository _repository;

  Future<Result<void>> call(Student student) async {
    if (student.id == null) {
      return const Result.failure(
        ValidationFailure('Aluno sem identificador não pode ser atualizado.'),
      );
    }

    final totalScore = ScoreCalculator.calculateTotalScore(student.ratings);
    final studentToSave = student.copyWith(totalScore: totalScore);

    final validationError = StudentValidator.validate(studentToSave);
    if (validationError != null) {
      return Result.failure(validationError);
    }

    return _repository.updateStudent(studentToSave);
  }
}
