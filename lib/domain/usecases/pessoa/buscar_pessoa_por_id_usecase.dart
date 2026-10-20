import '../../../core/result/result.dart';
import '../../entities/pessoa.dart';
import '../../repositories/pessoa_repository.dart';

class BuscarPessoaPorIdUseCase {
  BuscarPessoaPorIdUseCase(this._repository);
  final PessoaRepository _repository;

  Future<Result<Pessoa>> call(String id) => _repository.buscarPorId(id);
}
