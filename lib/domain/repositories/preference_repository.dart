import '../../core/result/result.dart';

abstract class PreferenceRepository {
  Future<Result<bool>> carregarTemaEscuro();
  Future<Result<void>> salvarTemaEscuro(bool escuro);
}
