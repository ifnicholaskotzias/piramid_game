import 'package:signals/signals.dart';

import '../../core/command/command.dart';
import '../../core/result/result.dart';
import '../../domain/entities/student.dart';
import '../../domain/facade/student_facade.dart';

class RankingViewModel {
  RankingViewModel(this._facade) {
    loadRankingCommand = Command0<List<Student>>(_loadRanking);
  }

  final StudentFacade _facade;

  final Signal<List<Student>> ranking = signal(<Student>[]);

  late final Command0<List<Student>> loadRankingCommand;

  Future<Result<List<Student>>> _loadRanking() async {
    final result = await _facade.calculateRanking();
    result.fold(
      onSuccess: (data) => ranking.value = data,
      onFailure: (_) {},
    );
    return result;
  }
}
