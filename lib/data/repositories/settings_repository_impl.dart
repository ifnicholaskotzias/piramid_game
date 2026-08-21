import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/repositories/settings_repository.dart';
import '../services/local_database_service.dart';
import '../services/sqflite_database_service.dart' show DatabaseException;

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._databaseService);

  final LocalDatabaseService _databaseService;

  @override
  Future<Result<String?>> getSetting(String key) async {
    try {
      final value = await _databaseService.getSetting(key);
      return Result.success(value);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao buscar configuração: $e'));
    }
  }

  @override
  Future<Result<void>> setSetting(String key, String value) async {
    try {
      await _databaseService.setSetting(key, value);
      return const Result.success(null);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao salvar configuração: $e'));
    }
  }
}
