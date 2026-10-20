import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/entities/avaliacao.dart';
import '../../domain/entities/pessoa.dart';
import '../../domain/entities/ranking_entry.dart';
import '../../domain/facade/avaliacao_facade.dart';
import '../../domain/facade/pessoa_facade.dart';
import '../../domain/facade/ranking_facade.dart';

class PessoaDetailViewModel {
  PessoaDetailViewModel({
    required PessoaFacade pessoaFacade,
    required AvaliacaoFacade avaliacaoFacade,
    required RankingFacade rankingFacade,
    required String? Function() uidAtual,
  })  : _pessoaFacade = pessoaFacade,
        _avaliacaoFacade = avaliacaoFacade,
        _rankingFacade = rankingFacade,
        _uidAtual = uidAtual {
    carregarPessoaCommand = Command1<Pessoa, String>(_carregarPessoa);
  }

  final PessoaFacade _pessoaFacade;
  final AvaliacaoFacade _avaliacaoFacade;
  final RankingFacade _rankingFacade;
  final String? Function() _uidAtual;

  final Signal<Pessoa?> pessoa = signal(null);

  final Signal<Avaliacao?> minhaAvaliacao = signal(null);

  final Signal<RankingEntry?> nivelLendaGlobal = signal(null);

  final Signal<bool> ehAutoavaliacao = signal(false);

  late final Command1<Pessoa, String> carregarPessoaCommand;

  bool get ehCriador {
    final uid = _uidAtual();
    final p = pessoa.value;
    return uid != null && p != null && p.criadoPor == uid;
  }

  Future<Result<Pessoa>> _carregarPessoa(String id) async {
    final result = await _pessoaFacade.buscar(id);
    if (result.isFailure) return result;

    final p = result.dataOrNull!;
    pessoa.value = p;
    ehAutoavaliacao.value = _avaliacaoFacade.ehAutoavaliacao(p);

    final avaliacao = await _avaliacaoFacade.consultarAvaliacao(id);
    avaliacao.fold(onSuccess: (a) => minhaAvaliacao.value = a, onFailure: (_) {});

    final ranking = await _rankingFacade.gerarRankingGlobal();
    ranking.fold(
      onSuccess: (entradas) {
        RankingEntry? encontrada;
        for (final e in entradas) {
          if (e.pessoa.id == id) encontrada = e;
        }
        nivelLendaGlobal.value = encontrada;
      },
      onFailure: (_) {},
    );

    return result;
  }
}
