import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/avaliacao_repository.dart';
import '../../repositories/pessoa_repository.dart';

class RemoverPessoaUseCase {
  RemoverPessoaUseCase(this._pessoaRepository, this._avaliacaoRepository, this._authRepository);
  final PessoaRepository _pessoaRepository;
  final AvaliacaoRepository _avaliacaoRepository;
  final AuthRepository _authRepository;

  Future<Result<void>> call(String pessoaId) async {
    final usuario = _authRepository.usuarioAtual;
    if (usuario == null) {
      return const Result.failure(AuthFailure('Faça login para remover pessoas.'));
    }

    final pessoaResult = await _pessoaRepository.buscarPorId(pessoaId);
    if (pessoaResult.isFailure) return Result.failure(pessoaResult.failureOrNull!);

    if (pessoaResult.dataOrNull!.criadoPor != usuario.uid) {
      return const Result.failure(
        PermissionFailure('Somente quem cadastrou a pessoa pode removê-la.'),
      );
    }

    final avaliacoes = await _avaliacaoRepository.removerPorPessoa(pessoaId);
    if (avaliacoes.isFailure) return avaliacoes;

    return _pessoaRepository.remover(pessoaId);
  }
}
