import '../../core/result/result.dart';
import '../entities/student.dart';
import '../repositories/student_repository.dart';

class GetStudentByIdUseCase {
  GetStudentByIdUseCase(this._repository);
  final StudentRepository _repository;

  Future<Result<Student>> call(int id) => _repository.getStudentById(id);
}
