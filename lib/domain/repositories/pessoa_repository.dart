import '../../core/result/result.dart';
import '../entities/pessoa.dart';

abstract class PessoaRepository {
  Future<Result<List<Pessoa>>> listar();
  Future<Result<Pessoa>> buscarPorId(String id);

  Future<Result<String>> cadastrar(Pessoa pessoa);
  Future<Result<void>> alterar(Pessoa pessoa);
  Future<Result<void>> remover(String id);
}
