import '../../core/result/result.dart';
import '../entities/student.dart';
import 'get_all_students_usecase.dart';
import 'load_saved_theme_usecase.dart';

class InitialAppData {
  final List<Student> students;
  final bool isDarkTheme;

  const InitialAppData({required this.students, required this.isDarkTheme});
}

class LoadInitialDataUseCase {
  LoadInitialDataUseCase({
    required GetAllStudentsUseCase getAllStudents,
    required LoadSavedThemeUseCase loadSavedTheme,
  })  : _getAllStudents = getAllStudents,
        _loadSavedTheme = loadSavedTheme;

  final GetAllStudentsUseCase _getAllStudents;
  final LoadSavedThemeUseCase _loadSavedTheme;

  Future<Result<InitialAppData>> call() async {
    final studentsResult = await _getAllStudents();
    if (studentsResult.isFailure) {
      return Result.failure(studentsResult.failureOrNull!);
    }

    final themeResult = await _loadSavedTheme();
    final isDark = themeResult.dataOrNull ?? false;

    return Result.success(
      InitialAppData(students: studentsResult.dataOrNull!, isDarkTheme: isDark),
    );
  }
}
