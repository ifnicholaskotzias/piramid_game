import '../../core/constants/app_collections.dart';
import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/entities/avaliacao.dart';
import '../../domain/repositories/avaliacao_repository.dart';
import '../models/avaliacao_model.dart';
import '../services/document_database_service.dart';

class AvaliacaoRepositoryImpl implements AvaliacaoRepository {
  AvaliacaoRepositoryImpl(this._database);

  final DocumentDatabaseService _database;

  @override
  Future<Result<Avaliacao?>> buscar({
    required String avaliadorUid,
    required String pessoaId,
  }) async {
    try {
      final doc = await _database.getDocument(
        AppCollections.avaliacoes,
        Avaliacao.gerarId(avaliadorUid, pessoaId),
      );
      return Result.success(doc == null ? null : AvaliacaoMapper.fromMap(doc.id, doc.data));
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao buscar avaliação: $e'));
    }
  }

  @override
  Future<Result<List<Avaliacao>>> buscarPorAvaliador(String avaliadorUid) async {
    try {
      final docs = await _database.getDocuments(
        AppCollections.avaliacoes,
        filters: [QueryFilter('avaliadorUid', avaliadorUid)],
      );
      return Result.success([for (final d in docs) AvaliacaoMapper.fromMap(d.id, d.data)]);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao buscar avaliações: $e'));
    }
  }

  @override
  Future<Result<void>> salvar(Avaliacao avaliacao) async {
    try {
      await _database.setDocument(
        AppCollections.avaliacoes,
        avaliacao.id,
        AvaliacaoMapper.toMap(avaliacao),
      );
      return const Result.success(null);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao salvar avaliação: $e'));
    }
  }

  @override
  Future<Result<void>> removerPorPessoa(String pessoaId) async {
    try {
      await _database.deleteDocuments(
        AppCollections.avaliacoes,
        filters: [QueryFilter('pessoaId', pessoaId)],
      );
      return const Result.success(null);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao remover avaliações: $e'));
    }
  }
}
