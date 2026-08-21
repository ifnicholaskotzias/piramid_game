import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:signals_flutter/signals_flutter.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'data/repositories/student_repository_impl.dart';
import 'data/services/sqflite_database_service.dart';
import 'domain/facade/student_facade.dart';
import 'domain/usecases/calculate_ranking_usecase.dart';
import 'domain/usecases/change_theme_usecase.dart';
import 'domain/usecases/delete_student_usecase.dart';
import 'domain/usecases/get_all_students_usecase.dart';
import 'domain/usecases/get_student_by_id_usecase.dart';
import 'domain/usecases/load_initial_data_usecase.dart';
import 'domain/usecases/load_saved_theme_usecase.dart';
import 'domain/usecases/register_student_usecase.dart';
import 'domain/usecases/update_student_usecase.dart';
import 'presentation/routes/app_router.dart';
import 'presentation/scope/app_scope.dart';
import 'presentation/viewmodels/theme_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  final databaseService = SqfliteDatabaseService();
  await databaseService.init();

  final studentRepository = StudentRepositoryImpl(databaseService);
  final settingsRepository = SettingsRepositoryImpl(databaseService);

  final getAllStudentsUseCase = GetAllStudentsUseCase(studentRepository);
  final loadSavedThemeUseCase = LoadSavedThemeUseCase(settingsRepository);

  final facade = StudentFacade(
    registerStudentUseCase: RegisterStudentUseCase(studentRepository),
    updateStudentUseCase: UpdateStudentUseCase(studentRepository),
    deleteStudentUseCase: DeleteStudentUseCase(studentRepository),
    getAllStudentsUseCase: getAllStudentsUseCase,
    getStudentByIdUseCase: GetStudentByIdUseCase(studentRepository),
    calculateRankingUseCase: CalculateRankingUseCase(studentRepository),
    changeThemeUseCase: ChangeThemeUseCase(settingsRepository),
    loadSavedThemeUseCase: loadSavedThemeUseCase,
    loadInitialDataUseCase: LoadInitialDataUseCase(
      getAllStudents: getAllStudentsUseCase,
      loadSavedTheme: loadSavedThemeUseCase,
    ),
  );

  final themeViewModel = ThemeViewModel(facade);
  final initialDataResult = await facade.loadInitialData();
  initialDataResult.fold(
    onSuccess: (data) => themeViewModel.setInitial(data.isDarkTheme),
    onFailure: (_) => themeViewModel.setInitial(false),
  );

  runApp(PiramidGameApp(facade: facade, themeViewModel: themeViewModel));
}

class PiramidGameApp extends StatelessWidget {
  const PiramidGameApp({
    super.key,
    required this.facade,
    required this.themeViewModel,
  });

  final StudentFacade facade;
  final ThemeViewModel themeViewModel;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      facade: facade,
      themeViewModel: themeViewModel,
      child: Watch((context) {
        return MaterialApp.router(
          title: 'PiramidGame IFPR',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeViewModel.themeMode,
          routerConfig: AppRouter.router,
        );
      }),
    );
  }
}
