import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/entities/student.dart';
import '../../domain/facade/student_facade.dart';

class StudentDetailViewModel {
  StudentDetailViewModel(this._facade) {
    loadStudentCommand = Command1<Student, int>(_loadStudent);
  }

  final StudentFacade _facade;

  final Signal<Student?> student = signal(null);

  late final Command1<Student, int> loadStudentCommand;

  Future<Result<Student>> _loadStudent(int id) async {
    final result = await _facade.getStudentById(id);
    result.fold(
      onSuccess: (data) => student.value = data,
      onFailure: (_) {},
    );
    return result;
  }
}
