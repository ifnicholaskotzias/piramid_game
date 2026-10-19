import '../utils/score_calculator.dart';

class Avaliacao {
  final String id;
  final String avaliadorUid;
  final String pessoaId;

  final Map<String, int> notas;
  final int pontuacaoTotal;
  final DateTime dataAvaliacao;

  const Avaliacao({
    required this.id,
    required this.avaliadorUid,
    required this.pessoaId,
    required this.notas,
    required this.pontuacaoTotal,
    required this.dataAvaliacao,
  });

  static String gerarId(String avaliadorUid, String pessoaId) => '${avaliadorUid}_$pessoaId';

  factory Avaliacao.criar({
    required String avaliadorUid,
    required String pessoaId,
    required Map<String, int> notas,
    required DateTime dataAvaliacao,
  }) {
    return Avaliacao(
      id: gerarId(avaliadorUid, pessoaId),
      avaliadorUid: avaliadorUid,
      pessoaId: pessoaId,
      notas: Map.unmodifiable(notas),
      pontuacaoTotal: ScoreCalculator.calculateTotalScore(notas),
      dataAvaliacao: dataAvaliacao,
    );
  }
}
