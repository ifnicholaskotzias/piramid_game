import '../../core/result/result.dart';
import '../entities/student.dart';

abstract class StudentRepository {
  Future<Result<List<Student>>> getAllStudents();
  Future<Result<Student>> getStudentById(int id);
  Future<Result<int>> createStudent(Student student);
  Future<Result<void>> updateStudent(Student student);
  Future<Result<void>> deleteStudent(int id);
}
