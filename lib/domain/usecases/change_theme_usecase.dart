import '../../core/result/result.dart';
import '../repositories/settings_repository.dart';

class ChangeThemeUseCase {
  ChangeThemeUseCase(this._repository);
  final SettingsRepository _repository;

  static const themeKey = 'app_theme_mode';
  static const lightValue = 'light';
  static const darkValue = 'dark';

  Future<Result<void>> call({required bool isDark}) {
    return _repository.setSetting(themeKey, isDark ? darkValue : lightValue);
  }
}
