import '../../core/result/result.dart';
import '../repositories/settings_repository.dart';
import 'change_theme_usecase.dart';

class LoadSavedThemeUseCase {
  LoadSavedThemeUseCase(this._repository);
  final SettingsRepository _repository;

  Future<Result<bool>> call() async {
    final result = await _repository.getSetting(ChangeThemeUseCase.themeKey);
    return result.fold(
      onSuccess: (value) => Result.success(value == ChangeThemeUseCase.darkValue),
      onFailure: (failure) => Result.failure(failure),
    );
  }
}
