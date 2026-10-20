import '../../core/result/result.dart';
import '../usecases/tema/alterar_tema_usecase.dart';
import '../usecases/tema/carregar_tema_salvo_usecase.dart';

class TemaFacade {
  TemaFacade({
    required AlterarTemaUseCase alterarTema,
    required CarregarTemaSalvoUseCase carregarTemaSalvo,
  })  : _alterarTema = alterarTema,
        _carregarTemaSalvo = carregarTemaSalvo;

  final AlterarTemaUseCase _alterarTema;
  final CarregarTemaSalvoUseCase _carregarTemaSalvo;

  Future<Result<void>> alterarTema({required bool escuro}) => _alterarTema(escuro: escuro);

  Future<Result<bool>> carregarTemaEscuro() => _carregarTemaSalvo();
}
