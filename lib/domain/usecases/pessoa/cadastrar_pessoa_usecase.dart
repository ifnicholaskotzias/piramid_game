import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../entities/pessoa.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/pessoa_repository.dart';
import '../../validators/pessoa_validator.dart';

class CadastrarPessoaUseCase {
  CadastrarPessoaUseCase(this._pessoaRepository, this._authRepository);
  final PessoaRepository _pessoaRepository;
  final AuthRepository _authRepository;

  Future<Result<String>> call(Pessoa pessoa, {bool souEu = false}) async {
    final usuario = _authRepository.usuarioAtual;
    if (usuario == null) {
      return const Result.failure(AuthFailure('Faça login para cadastrar pessoas.'));
    }

    final paraSalvar = Pessoa(
      nome: pessoa.nome.trim(),
      apelido: pessoa.temApelido ? pessoa.apelido!.trim() : null,
      curso: pessoa.curso,
      turma: pessoa.turma,
      dataNascimento: pessoa.dataNascimento,
      criadoPor: usuario.uid,
      usuarioUid: souEu ? usuario.uid : null,
    );

    final erro = PessoaValidator.validate(paraSalvar);
    if (erro != null) return Result.failure(erro);

    if (souEu) {
      final jaVinculada = await _verificarVinculoExistente(usuario.uid, ignorarId: null);
      if (jaVinculada != null) return Result.failure(jaVinculada);
    }

    return _pessoaRepository.cadastrar(paraSalvar);
  }

  Future<Failure?> _verificarVinculoExistente(String uid, {String? ignorarId}) async {
    final lista = await _pessoaRepository.listar();
    if (lista.isFailure) return lista.failureOrNull;
    final existe = lista.dataOrNull!.any((p) => p.usuarioUid == uid && p.id != ignorarId);
    if (existe) {
      return const ValidationFailure('Você já possui uma pessoa vinculada ao seu usuário.');
    }
    return null;
  }
}
