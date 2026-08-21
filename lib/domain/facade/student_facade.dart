import '../../core/result/result.dart';
import '../entities/student.dart';
import '../usecases/calculate_ranking_usecase.dart';
import '../usecases/change_theme_usecase.dart';
import '../usecases/delete_student_usecase.dart';
import '../usecases/get_all_students_usecase.dart';
import '../usecases/get_student_by_id_usecase.dart';
import '../usecases/load_initial_data_usecase.dart';
import '../usecases/load_saved_theme_usecase.dart';
import '../usecases/register_student_usecase.dart';
import '../usecases/update_student_usecase.dart';

class StudentFacade {
  StudentFacade({
    required this.registerStudentUseCase,
    required this.updateStudentUseCase,
    required this.deleteStudentUseCase,
    required this.getAllStudentsUseCase,
    required this.getStudentByIdUseCase,
    required this.calculateRankingUseCase,
    required this.changeThemeUseCase,
    required this.loadSavedThemeUseCase,
    required this.loadInitialDataUseCase,
  });

  final RegisterStudentUseCase registerStudentUseCase;
  final UpdateStudentUseCase updateStudentUseCase;
  final DeleteStudentUseCase deleteStudentUseCase;
  final GetAllStudentsUseCase getAllStudentsUseCase;
  final GetStudentByIdUseCase getStudentByIdUseCase;
  final CalculateRankingUseCase calculateRankingUseCase;
  final ChangeThemeUseCase changeThemeUseCase;
  final LoadSavedThemeUseCase loadSavedThemeUseCase;
  final LoadInitialDataUseCase loadInitialDataUseCase;

  Future<Result<int>> registerStudent(Student student) => registerStudentUseCase(student);

  Future<Result<void>> updateStudent(Student student) => updateStudentUseCase(student);

  Future<Result<void>> deleteStudent(int id) => deleteStudentUseCase(id);

  Future<Result<List<Student>>> getAllStudents() => getAllStudentsUseCase();

  Future<Result<Student>> getStudentById(int id) => getStudentByIdUseCase(id);

  Future<Result<List<Student>>> calculateRanking() => calculateRankingUseCase();

  Future<Result<void>> changeTheme({required bool isDark}) =>
      changeThemeUseCase(isDark: isDark);

  Future<Result<bool>> loadSavedTheme() => loadSavedThemeUseCase();

  Future<Result<InitialAppData>> loadInitialData() => loadInitialDataUseCase();
}
