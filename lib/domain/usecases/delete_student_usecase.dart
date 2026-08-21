import '../../core/result/result.dart';
import '../repositories/student_repository.dart';

class DeleteStudentUseCase {
  DeleteStudentUseCase(this._repository);
  final StudentRepository _repository;

  Future<Result<void>> call(int studentId) => _repository.deleteStudent(studentId);
}
