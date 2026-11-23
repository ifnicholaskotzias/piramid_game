import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../entities/pessoa.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/pessoa_repository.dart';
import '../../validators/pessoa_validator.dart';

class AlterarPessoaUseCase {
  AlterarPessoaUseCase(this._pessoaRepository, this._authRepository);
  final PessoaRepository _pessoaRepository;
  final AuthRepository _authRepository;

  Future<Result<void>> call(Pessoa pessoa, {bool souEu = false}) async {
    final usuario = _authRepository.usuarioAtual;
    if (usuario == null) {
      return const Result.failure(
          AuthFailure('Faça login para alterar pessoas.'));
    }

    final id = pessoa.id;
    if (id == null) {
      return const Result.failure(
        ValidationFailure('Pessoa sem identificador não pode ser alterada.'),
      );
    }

    final atualResult = await _pessoaRepository.buscarPorId(id);
    if (atualResult.isFailure)
      return Result.failure(atualResult.failureOrNull!);
    final atual = atualResult.dataOrNull!;

    if (atual.criadoPor != usuario.uid) {
      return const Result.failure(
        PermissionFailure('Somente quem cadastrou a pessoa pode alterá-la.'),
      );
    }

    final paraSalvar = Pessoa(
      id: id,
      nome: pessoa.nome.trim(),
      apelido: pessoa.temApelido ? pessoa.apelido!.trim() : null,
      curso: pessoa.curso,
      turma: pessoa.turma,
      dataNascimento: pessoa.dataNascimento,
      criadoPor: atual.criadoPor,
      usuarioUid: souEu ? usuario.uid : null,
      fotoUrl: pessoa.fotoUrl,
    );

    final erro = PessoaValidator.validate(paraSalvar);
    if (erro != null) return Result.failure(erro);

    if (souEu) {
      final lista = await _pessoaRepository.listar();
      if (lista.isFailure) return Result.failure(lista.failureOrNull!);
      final jaVinculada = lista.dataOrNull!
          .any((p) => p.usuarioUid == usuario.uid && p.id != id);
      if (jaVinculada) {
        return const Result.failure(
          ValidationFailure(
              'Você já possui outra pessoa vinculada ao seu usuário.'),
        );
      }
    }

    return _pessoaRepository.alterar(paraSalvar);
  }
}
