import '../../core/constants/app_collections.dart';
import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/entities/pessoa.dart';
import '../../domain/repositories/pessoa_repository.dart';
import '../models/pessoa_model.dart';
import '../services/document_database_service.dart';

class PessoaRepositoryImpl implements PessoaRepository {
  PessoaRepositoryImpl(this._database);

  final DocumentDatabaseService _database;

  @override
  Future<Result<List<Pessoa>>> listar() async {
    try {
      final docs = await _database.getDocuments(AppCollections.pessoas);
      return Result.success([for (final d in docs) PessoaMapper.fromMap(d.id, d.data)]);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao buscar pessoas: $e'));
    }
  }

  @override
  Future<Result<Pessoa>> buscarPorId(String id) async {
    try {
      final doc = await _database.getDocument(AppCollections.pessoas, id);
      if (doc == null) {
        return const Result.failure(NotFoundFailure('Pessoa não encontrada.'));
      }
      return Result.success(PessoaMapper.fromMap(doc.id, doc.data));
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao buscar pessoa: $e'));
    }
  }

  @override
  Future<Result<String>> cadastrar(Pessoa pessoa) async {
    try {
      final id = await _database.addDocument(AppCollections.pessoas, PessoaMapper.toMap(pessoa));
      return Result.success(id);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao cadastrar pessoa: $e'));
    }
  }

  @override
  Future<Result<void>> alterar(Pessoa pessoa) async {
    final id = pessoa.id;
    if (id == null) {
      return const Result.failure(
        ValidationFailure('Pessoa sem identificador não pode ser alterada.'),
      );
    }
    try {
      await _database.setDocument(AppCollections.pessoas, id, PessoaMapper.toMap(pessoa));
      return const Result.success(null);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao alterar pessoa: $e'));
    }
  }

  @override
  Future<Result<void>> remover(String id) async {
    try {
      await _database.deleteDocument(AppCollections.pessoas, id);
      return const Result.success(null);
    } on DatabaseException catch (e) {
      return Result.failure(DatabaseFailure(e.message));
    } catch (e) {
      return Result.failure(UnknownFailure('Erro ao remover pessoa: $e'));
    }
  }
}
