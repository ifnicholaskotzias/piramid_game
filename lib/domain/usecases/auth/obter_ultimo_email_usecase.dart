import '../../../core/result/result.dart';
import '../../repositories/auth_repository.dart';

class ObterUltimoEmailUseCase {
  ObterUltimoEmailUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<String?>> call() => _repository.ultimoEmail();
}
