import '../../../core/result/result.dart';
import '../../repositories/preference_repository.dart';

class AlterarTemaUseCase {
  AlterarTemaUseCase(this._repository);
  final PreferenceRepository _repository;

  Future<Result<void>> call({required bool escuro}) => _repository.salvarTemaEscuro(escuro);
}
