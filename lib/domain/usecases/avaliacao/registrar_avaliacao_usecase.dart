import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../entities/avaliacao.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/avaliacao_repository.dart';
import '../../repositories/pessoa_repository.dart';
import '../../validators/avaliacao_validator.dart';
import 'verificar_autoavaliacao_usecase.dart';

class RegistrarAvaliacaoUseCase {
  RegistrarAvaliacaoUseCase({
    required AvaliacaoRepository avaliacaoRepository,
    required PessoaRepository pessoaRepository,
    required AuthRepository authRepository,
    required VerificarAutoavaliacaoUseCase verificarAutoavaliacao,
    DateTime Function()? agora,
  })  : _avaliacaoRepository = avaliacaoRepository,
        _pessoaRepository = pessoaRepository,
        _authRepository = authRepository,
        _verificarAutoavaliacao = verificarAutoavaliacao,
        _agora = agora ?? DateTime.now;

  final AvaliacaoRepository _avaliacaoRepository;
  final PessoaRepository _pessoaRepository;
  final AuthRepository _authRepository;
  final VerificarAutoavaliacaoUseCase _verificarAutoavaliacao;
  final DateTime Function() _agora;

  Future<Result<void>> call({
    required String pessoaId,
    required Map<String, int> notas,
  }) async {
    final usuario = _authRepository.usuarioAtual;
    if (usuario == null) {
      return const Result.failure(AuthFailure('Faça login para avaliar.'));
    }

    final pessoaResult = await _pessoaRepository.buscarPorId(pessoaId);
    if (pessoaResult.isFailure) return Result.failure(pessoaResult.failureOrNull!);

    if (_verificarAutoavaliacao(pessoaResult.dataOrNull!)) {
      return const Result.failure(ValidationFailure('Você não pode avaliar a si próprio.'));
    }

    final existente = await _avaliacaoRepository.buscar(
      avaliadorUid: usuario.uid,
      pessoaId: pessoaId,
    );
    if (existente.isFailure) return Result.failure(existente.failureOrNull!);
    if (existente.dataOrNull != null) {
      return const Result.failure(
        ValidationFailure(
          'Você já avaliou esta pessoa. Altere sua avaliação existente.',
        ),
      );
    }

    final avaliacao = Avaliacao.criar(
      avaliadorUid: usuario.uid,
      pessoaId: pessoaId,
      notas: notas,
      dataAvaliacao: _agora(),
    );

    final erro = AvaliacaoValidator.validate(avaliacao);
    if (erro != null) return Result.failure(erro);

    return _avaliacaoRepository.salvar(avaliacao);
  }
}
