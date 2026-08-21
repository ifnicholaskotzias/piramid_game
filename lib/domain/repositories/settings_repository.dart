import '../../core/result/result.dart';

abstract class SettingsRepository {
  Future<Result<String?>> getSetting(String key);
  Future<Result<void>> setSetting(String key, String value);
}
