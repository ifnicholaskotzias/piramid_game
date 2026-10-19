import '../../core/constants/app_criteria.dart';
import '../../domain/entities/avaliacao.dart';

class AvaliacaoMapper {
  AvaliacaoMapper._();

  static Avaliacao fromMap(String id, Map<String, dynamic> map) {
    final notas = <String, int>{
      for (final key in AppCriteria.keys)
        if (map[key] is num) key: (map[key] as num).toInt(),
    };
    final data = map['dataAvaliacao'];
    return Avaliacao(
      id: id,
      avaliadorUid: map['avaliadorUid'] as String,
      pessoaId: map['pessoaId'] as String,
      notas: notas,
      pontuacaoTotal: (map['pontuacaoTotal'] as num).toInt(),
      dataAvaliacao: data is DateTime ? data : DateTime.parse(data as String),
    );
  }

  static Map<String, dynamic> toMap(Avaliacao avaliacao) {
    return {
      'avaliadorUid': avaliacao.avaliadorUid,
      'pessoaId': avaliacao.pessoaId,
      for (final entry in avaliacao.notas.entries) entry.key: entry.value,
      'pontuacaoTotal': avaliacao.pontuacaoTotal,
      'dataAvaliacao': avaliacao.dataAvaliacao,
    };
  }
}
