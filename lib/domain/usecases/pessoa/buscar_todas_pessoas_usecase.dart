import '../../../core/result/result.dart';
import '../../entities/pessoa.dart';
import '../../repositories/pessoa_repository.dart';

class BuscarTodasPessoasUseCase {
  BuscarTodasPessoasUseCase(this._repository);
  final PessoaRepository _repository;

  Future<Result<List<Pessoa>>> call() async {
    final result = await _repository.listar();
    return result.fold(
      onSuccess: (lista) {
        final ordenada = List<Pessoa>.from(lista)
          ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
        return Result.success(ordenada);
      },
      onFailure: (failure) => Result.failure(failure),
    );
  }
}
