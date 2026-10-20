import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/entities/ranking_entry.dart';
import '../../domain/facade/ranking_facade.dart';

class RankingViewModel {
  RankingViewModel(this._facade) {
    carregarRankingPessoalCommand = Command0<List<RankingEntry>>(_carregarPessoal);
    carregarRankingGlobalCommand = Command0<List<RankingEntry>>(_carregarGlobal);
  }

  final RankingFacade _facade;

  final Signal<List<RankingEntry>> rankingPessoal = signal(<RankingEntry>[]);
  final Signal<List<RankingEntry>> rankingGlobal = signal(<RankingEntry>[]);

  late final Command0<List<RankingEntry>> carregarRankingPessoalCommand;
  late final Command0<List<RankingEntry>> carregarRankingGlobalCommand;

  Future<Result<List<RankingEntry>>> _carregarPessoal() async {
    final result = await _facade.gerarRankingPessoal();
    result.fold(onSuccess: (data) => rankingPessoal.value = data, onFailure: (_) {});
    return result;
  }

  Future<Result<List<RankingEntry>>> _carregarGlobal() async {
    final result = await _facade.gerarRankingGlobal();
    result.fold(onSuccess: (data) => rankingGlobal.value = data, onFailure: (_) {});
    return result;
  }
}
