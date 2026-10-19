import '../../core/result/result.dart';
import '../entities/avaliacao.dart';

abstract class AvaliacaoRepository {
  Future<Result<Avaliacao?>> buscar({required String avaliadorUid, required String pessoaId});

  Future<Result<List<Avaliacao>>> buscarPorAvaliador(String avaliadorUid);

  Future<Result<void>> salvar(Avaliacao avaliacao);

  Future<Result<void>> removerPorPessoa(String pessoaId);
}
