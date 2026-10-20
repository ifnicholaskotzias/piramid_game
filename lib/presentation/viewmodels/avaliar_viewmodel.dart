import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/constants/app_criteria.dart';
import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/entities/pessoa.dart';
import '../../domain/facade/avaliacao_facade.dart';
import '../../domain/facade/pessoa_facade.dart';

class AvaliarViewModel {
  AvaliarViewModel({
    required PessoaFacade pessoaFacade,
    required AvaliacaoFacade avaliacaoFacade,
  })  : _pessoaFacade = pessoaFacade,
        _avaliacaoFacade = avaliacaoFacade {
    carregarCommand = Command1<Pessoa, String>(_carregar);
    avaliarPessoaCommand = Command0<void>(_avaliar);
  }

  final PessoaFacade _pessoaFacade;
  final AvaliacaoFacade _avaliacaoFacade;

  final Signal<Pessoa?> pessoa = signal(null);

  final Signal<Map<String, int>> notas = signal({
    for (final c in AppCriteria.all) c.key: 0,
  });

  final Signal<bool> jaAvaliou = signal(false);

  final Signal<bool> ehAutoavaliacao = signal(false);

  late final Command1<Pessoa, String> carregarCommand;
  late final Command0<void> avaliarPessoaCommand;

  int get pontuacaoTotal => notas.value.values.fold(0, (a, b) => a + b);

  bool get todosCriteriosAvaliados =>
      notas.value.values.every((v) => v >= AppCriteria.minStars);

  void definirNota(String criterio, int valor) {
    notas.value = {...notas.value, criterio: valor};
  }

  Future<Result<Pessoa>> _carregar(String pessoaId) async {
    final result = await _pessoaFacade.buscar(pessoaId);
    if (result.isFailure) return result;

    final p = result.dataOrNull!;
    pessoa.value = p;
    ehAutoavaliacao.value = _avaliacaoFacade.ehAutoavaliacao(p);

    final existente = await _avaliacaoFacade.consultarAvaliacao(pessoaId);
    existente.fold(
      onSuccess: (avaliacao) {
        if (avaliacao == null) return;
        jaAvaliou.value = true;
        notas.value = {
          for (final c in AppCriteria.all) c.key: avaliacao.notas[c.key] ?? 0,
        };
      },
      onFailure: (_) {},
    );

    return result;
  }

  Future<Result<void>> _avaliar() async {
    final id = pessoa.value?.id;
    if (id == null) {
      return const Result.failure(NotFoundFailure('Pessoa não encontrada.'));
    }
    if (jaAvaliou.value) {
      return _avaliacaoFacade.alterarAvaliacao(pessoaId: id, notas: notas.value);
    }
    return _avaliacaoFacade.avaliar(pessoaId: id, notas: notas.value);
  }
}
