import '../../core/result/result.dart';
import '../entities/student.dart';
import '../repositories/student_repository.dart';

class GetAllStudentsUseCase {
  GetAllStudentsUseCase(this._repository);
  final StudentRepository _repository;

  Future<Result<List<Student>>> call() => _repository.getAllStudents();
}
