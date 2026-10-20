import '../../core/constants/app_collections.dart';
import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/repositories/ranking_repository.dart';
import '../models/avaliacao_model.dart';
import '../models/pessoa_model.dart';
import '../services/document_database_service.dart';

class RankingRepositoryImpl implements RankingRepository {
  RankingRepositoryImpl(this._database);

  final DocumentDatabaseService _database;

  @override
  Future<Result<DadosRanking>> carregarDados({String? avaliadorUid}) async {
    try {
      final pessoasDocs = await _database.getDocuments(AppCollections.pessoas);
      final avaliacoesDocs = await _database.getDocuments(
        AppCollections.avaliacoes,
        filters: [if (avaliadorUid != null) QueryFilter('avaliadorUid', avaliadorUid)],
      );
      return Result.success(
        DadosRanking(
          pessoas: [for (final d in pessoasDocs) PessoaMapper.fromMap(d.id, d.data)],
          avaliacoes: [for (final d in avaliacoesDocs) AvaliacaoMapper.fromMap(d.id, d.data)],
        ),
      );
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao carregar dados do ranking: $e'));
    }
  }
}
