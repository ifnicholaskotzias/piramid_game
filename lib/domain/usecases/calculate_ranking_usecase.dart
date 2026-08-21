import '../../core/result/result.dart';
import '../entities/student.dart';
import '../repositories/student_repository.dart';

class CalculateRankingUseCase {
  CalculateRankingUseCase(this._repository);
  final StudentRepository _repository;

  Future<Result<List<Student>>> call() async {
    final result = await _repository.getAllStudents();
    return result.fold(
      onSuccess: (students) {
        final ranked = List<Student>.from(students)
          ..sort((a, b) {
            final scoreCompare = b.totalScore.compareTo(a.totalScore);
            if (scoreCompare != 0) return scoreCompare;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
        return Result.success(ranked);
      },
      onFailure: (failure) => Result.failure(failure),
    );
  }
}
