import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/entities/pessoa.dart';
import '../../domain/entities/ranking_entry.dart';
import '../../domain/facade/pessoa_facade.dart';
import '../../domain/facade/ranking_facade.dart';

class PessoaListViewModel {
  PessoaListViewModel({
    required PessoaFacade pessoaFacade,
    required RankingFacade rankingFacade,
    required String? Function() uidAtual,
  })  : _pessoaFacade = pessoaFacade,
        _rankingFacade = rankingFacade,
        _uidAtual = uidAtual {
    carregarPessoasCommand = Command0<List<Pessoa>>(_carregarPessoas);
    removerPessoaCommand = Command1<void, String>(_removerPessoa);
  }

  final PessoaFacade _pessoaFacade;
  final RankingFacade _rankingFacade;
  final String? Function() _uidAtual;

  final Signal<List<Pessoa>> pessoas = signal(<Pessoa>[]);

  final Signal<Map<String, RankingEntry>> nivelLendaPorPessoa = signal(<String, RankingEntry>{});

  late final Command0<List<Pessoa>> carregarPessoasCommand;
  late final Command1<void, String> removerPessoaCommand;

  bool podeGerenciar(Pessoa pessoa) {
    final uid = _uidAtual();
    return uid != null && pessoa.criadoPor == uid;
  }

  Future<Result<List<Pessoa>>> _carregarPessoas() async {
    final result = await _pessoaFacade.listar();
    result.fold(onSuccess: (data) => pessoas.value = data, onFailure: (_) {});

    if (result.isSuccess) {
      final ranking = await _rankingFacade.gerarRankingGlobal();
      ranking.fold(
        onSuccess: (entradas) => nivelLendaPorPessoa.value = {
          for (final e in entradas)
            if (e.pessoa.id != null) e.pessoa.id!: e,
        },
        onFailure: (_) {},
      );
    }
    return result;
  }

  Future<Result<void>> _removerPessoa(String id) async {
    final result = await _pessoaFacade.remover(id);
    if (result.isSuccess) await _carregarPessoas();
    return result;
  }
}
