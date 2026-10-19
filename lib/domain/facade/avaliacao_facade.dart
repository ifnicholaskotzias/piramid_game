import '../../core/result/result.dart';
import '../entities/avaliacao.dart';
import '../entities/pessoa.dart';
import '../usecases/avaliacao/alterar_avaliacao_usecase.dart';
import '../usecases/avaliacao/buscar_avaliacoes_do_usuario_usecase.dart';
import '../usecases/avaliacao/consultar_avaliacao_usecase.dart';
import '../usecases/avaliacao/registrar_avaliacao_usecase.dart';
import '../usecases/avaliacao/verificar_autoavaliacao_usecase.dart';

class AvaliacaoFacade {
  AvaliacaoFacade({
    required RegistrarAvaliacaoUseCase registrarAvaliacao,
    required AlterarAvaliacaoUseCase alterarAvaliacao,
    required ConsultarAvaliacaoUseCase consultarAvaliacao,
    required BuscarAvaliacoesDoUsuarioUseCase buscarAvaliacoesDoUsuario,
    required VerificarAutoavaliacaoUseCase verificarAutoavaliacao,
  })  : _registrarAvaliacao = registrarAvaliacao,
        _alterarAvaliacao = alterarAvaliacao,
        _consultarAvaliacao = consultarAvaliacao,
        _buscarAvaliacoesDoUsuario = buscarAvaliacoesDoUsuario,
        _verificarAutoavaliacao = verificarAutoavaliacao;

  final RegistrarAvaliacaoUseCase _registrarAvaliacao;
  final AlterarAvaliacaoUseCase _alterarAvaliacao;
  final ConsultarAvaliacaoUseCase _consultarAvaliacao;
  final BuscarAvaliacoesDoUsuarioUseCase _buscarAvaliacoesDoUsuario;
  final VerificarAutoavaliacaoUseCase _verificarAutoavaliacao;

  Future<Result<void>> avaliar({required String pessoaId, required Map<String, int> notas}) =>
      _registrarAvaliacao(pessoaId: pessoaId, notas: notas);

  Future<Result<void>> alterarAvaliacao({
    required String pessoaId,
    required Map<String, int> notas,
  }) =>
      _alterarAvaliacao(pessoaId: pessoaId, notas: notas);

  Future<Result<Avaliacao?>> consultarAvaliacao(String pessoaId) => _consultarAvaliacao(pessoaId);

  Future<Result<List<Avaliacao>>> carregarAvaliacoes() => _buscarAvaliacoesDoUsuario();

  bool ehAutoavaliacao(Pessoa pessoa) => _verificarAutoavaliacao(pessoa);
}
