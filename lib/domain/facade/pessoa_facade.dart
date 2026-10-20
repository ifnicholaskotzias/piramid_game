import '../../core/result/result.dart';
import '../entities/pessoa.dart';
import '../usecases/pessoa/alterar_pessoa_usecase.dart';
import '../usecases/pessoa/buscar_pessoa_por_id_usecase.dart';
import '../usecases/pessoa/buscar_todas_pessoas_usecase.dart';
import '../usecases/pessoa/cadastrar_pessoa_usecase.dart';
import '../usecases/pessoa/remover_pessoa_usecase.dart';

class PessoaFacade {
  PessoaFacade({
    required CadastrarPessoaUseCase cadastrarPessoa,
    required AlterarPessoaUseCase alterarPessoa,
    required RemoverPessoaUseCase removerPessoa,
    required BuscarTodasPessoasUseCase buscarTodasPessoas,
    required BuscarPessoaPorIdUseCase buscarPessoaPorId,
  })  : _cadastrarPessoa = cadastrarPessoa,
        _alterarPessoa = alterarPessoa,
        _removerPessoa = removerPessoa,
        _buscarTodasPessoas = buscarTodasPessoas,
        _buscarPessoaPorId = buscarPessoaPorId;

  final CadastrarPessoaUseCase _cadastrarPessoa;
  final AlterarPessoaUseCase _alterarPessoa;
  final RemoverPessoaUseCase _removerPessoa;
  final BuscarTodasPessoasUseCase _buscarTodasPessoas;
  final BuscarPessoaPorIdUseCase _buscarPessoaPorId;

  Future<Result<String>> cadastrar(Pessoa pessoa, {bool souEu = false}) =>
      _cadastrarPessoa(pessoa, souEu: souEu);

  Future<Result<void>> alterar(Pessoa pessoa, {bool souEu = false}) =>
      _alterarPessoa(pessoa, souEu: souEu);

  Future<Result<void>> remover(String id) => _removerPessoa(id);

  Future<Result<List<Pessoa>>> listar() => _buscarTodasPessoas();

  Future<Result<Pessoa>> buscar(String id) => _buscarPessoaPorId(id);
}
