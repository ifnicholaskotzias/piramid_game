import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/repositories/preference_repository.dart';
import '../services/local_storage_service.dart';

class PreferenceRepositoryImpl implements PreferenceRepository {
  PreferenceRepositoryImpl(this._storage);

  final LocalStorageService _storage;

  static const String temaEscuroKey = 'pref_tema_escuro';

  @override
  Future<Result<bool>> carregarTemaEscuro() async {
    try {
      return Result.success(await _storage.getBool(temaEscuroKey) ?? false);
    } catch (e) {
      return Result.failure(LocalStorageFailure('Erro ao carregar o tema: $e'));
    }
  }

  @override
  Future<Result<void>> salvarTemaEscuro(bool escuro) async {
    try {
      await _storage.setBool(temaEscuroKey, escuro);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(LocalStorageFailure('Erro ao salvar o tema: $e'));
    }
  }
}
