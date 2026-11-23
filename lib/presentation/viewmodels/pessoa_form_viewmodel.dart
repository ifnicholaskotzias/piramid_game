import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/constants/app_courses.dart';
import '../../core/result/result.dart';
import '../../domain/entities/pessoa.dart';
import '../../domain/facade/pessoa_facade.dart';

class PessoaFormViewModel {
  PessoaFormViewModel(this._facade) {
    carregarPessoaCommand = Command1<Pessoa, String>(_carregarPessoa);
    cadastrarPessoaCommand = Command0<String>(_cadastrar);
    alterarPessoaCommand = Command0<void>(_alterar);
  }

  final PessoaFacade _facade;

  final Signal<String?> editingId = signal(null);
  final Signal<String> nome = signal('');
  final Signal<String> apelido = signal('');
  final Signal<String?> fotoUrl = signal(null);
  final Signal<String> curso = signal(AppCourses.all.first);
  final Signal<int?> turma = signal(null);
  final Signal<DateTime?> dataNascimento = signal(null);

  final Signal<bool> souEu = signal(false);

  late final Command1<Pessoa, String> carregarPessoaCommand;
  late final Command0<String> cadastrarPessoaCommand;
  late final Command0<void> alterarPessoaCommand;

  bool get isEditing => editingId.value != null;

  Future<Result<Pessoa>> _carregarPessoa(String id) async {
    final result = await _facade.buscar(id);
    result.fold(
      onSuccess: (p) {
        editingId.value = p.id;
        nome.value = p.nome;
        apelido.value = p.apelido ?? '';
        fotoUrl.value = p.fotoUrl;
        curso.value = p.curso;
        turma.value = p.turma;
        dataNascimento.value = p.dataNascimento;
        souEu.value = p.usuarioUid != null;
      },
      onFailure: (_) {},
    );
    return result;
  }

  Pessoa _montarPessoa() {
    final apelidoLimpo = apelido.value.trim();
    return Pessoa(
      id: editingId.value,
      nome: nome.value.trim(),
      apelido: apelidoLimpo.isEmpty ? null : apelidoLimpo,
      curso: curso.value,
      turma: turma.value ?? 0,
      dataNascimento: dataNascimento.value ?? DateTime.now(),
      criadoPor: '',
      fotoUrl: fotoUrl.value,
    );
  }

  Future<Result<String>> _cadastrar() =>
      _facade.cadastrar(_montarPessoa(), souEu: souEu.value);

  Future<Result<void>> _alterar() =>
      _facade.alterar(_montarPessoa(), souEu: souEu.value);
}
