import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/constants/app_courses.dart';
import '../../core/constants/app_criteria.dart';
import '../../core/result/result.dart';
import '../../domain/entities/student.dart';
import '../../domain/entities/student_rating.dart';
import '../../domain/facade/student_facade.dart';

class StudentFormViewModel {
  StudentFormViewModel(this._facade) {
    saveCommand = Command0<int>(_save);
    loadStudentCommand = Command1<Student, int>(_loadStudentForEdit);
  }

  final StudentFacade _facade;

  final Signal<int?> editingId = signal(null);
  final Signal<String> name = signal('');
  final Signal<String> nickname = signal('');
  final Signal<String> course = signal(AppCourses.all.first);
  final Signal<int?> classYear = signal(null);
  final Signal<DateTime?> birthDate = signal(null);

  final Signal<Map<String, int>> scores = signal({
    for (final c in AppCriteria.all) c.key: 0,
  });

  late final Command0<int> saveCommand;
  late final Command1<Student, int> loadStudentCommand;

  bool get isEditing => editingId.value != null;

  int get totalScore => scores.value.values.fold(0, (a, b) => a + b);

  bool get allCriteriaRated => scores.value.values.every((v) => v >= AppCriteria.minStars);

  void setScore(String criterionKey, int value) {
    scores.value = {...scores.value, criterionKey: value};
  }

  Future<Result<Student>> _loadStudentForEdit(int id) async {
    final result = await _facade.getStudentById(id);
    result.fold(
      onSuccess: (student) {
        editingId.value = student.id;
        name.value = student.name;
        nickname.value = student.nickname ?? '';
        course.value = student.course;
        classYear.value = student.classYear;
        birthDate.value = student.birthDate;

        final map = <String, int>{for (final c in AppCriteria.all) c.key: 0};
        for (final rating in student.ratings) {
          map[rating.criterionKey] = rating.score;
        }
        scores.value = map;
      },
      onFailure: (_) {},
    );
    return result;
  }

  Future<Result<int>> _save() async {
    final ratings = scores.value.entries
        .map((entry) => StudentRating(criterionKey: entry.key, score: entry.value))
        .toList();

    final student = Student(
      id: editingId.value,
      name: name.value.trim(),
      course: course.value,
      classYear: classYear.value ?? 0,
      nickname: nickname.value.trim().isEmpty ? null : nickname.value.trim(),
      birthDate: birthDate.value ?? DateTime.now(),
      ratings: ratings,
      totalScore: 0,
    );

    if (isEditing) {
      final result = await _facade.updateStudent(student);
      return result.fold(
        onSuccess: (_) => Result.success(student.id!),
        onFailure: (failure) => Result.failure(failure),
      );
    }

    return _facade.registerStudent(student);
  }
}
