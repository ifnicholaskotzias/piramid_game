import '../../../core/result/result.dart';
import '../../repositories/preference_repository.dart';

class CarregarTemaSalvoUseCase {
  CarregarTemaSalvoUseCase(this._repository);
  final PreferenceRepository _repository;

  Future<Result<bool>> call() => _repository.carregarTemaEscuro();
}
