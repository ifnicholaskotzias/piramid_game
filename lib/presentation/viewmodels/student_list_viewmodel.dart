import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/entities/student.dart';
import '../../domain/facade/student_facade.dart';

class StudentListViewModel {
  StudentListViewModel(this._facade) {
    loadStudentsCommand = Command0<List<Student>>(_loadStudents);
    deleteStudentCommand = Command1<void, int>(_deleteStudent);
  }

  final StudentFacade _facade;

  final Signal<List<Student>> students = signal(<Student>[]);

  late final Command0<List<Student>> loadStudentsCommand;
  late final Command1<void, int> deleteStudentCommand;

  Future<Result<List<Student>>> _loadStudents() async {
    final result = await _facade.getAllStudents();
    result.fold(
      onSuccess: (data) => students.value = data,
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<void>> _deleteStudent(int id) async {
    final result = await _facade.deleteStudent(id);
    if (result.isSuccess) {
      await _loadStudents();
    }
    return result;
  }
}
