import '../../core/result/result.dart';
import '../entities/student.dart';
import '../repositories/student_repository.dart';
import '../utils/score_calculator.dart';
import '../validators/student_validator.dart';

class RegisterStudentUseCase {
  RegisterStudentUseCase(this._repository);
  final StudentRepository _repository;

  Future<Result<int>> call(Student student) async {
    final totalScore = ScoreCalculator.calculateTotalScore(student.ratings);
    final studentToSave = student.copyWith(totalScore: totalScore);

    final validationError = StudentValidator.validate(studentToSave);
    if (validationError != null) {
      return Result.failure(validationError);
    }

    return _repository.createStudent(studentToSave);
  }
}
