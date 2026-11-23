import '../../domain/entities/pessoa.dart';

class PessoaMapper {
  PessoaMapper._();

  static Pessoa fromMap(String id, Map<String, dynamic> map) {
    return Pessoa(
      id: id,
      nome: map['nome'] as String,
      apelido: map['apelido'] as String?,
      curso: map['curso'] as String,
      turma: (map['turma'] as num).toInt(),
      dataNascimento: _toDate(map['dataNascimento']),
      criadoPor: (map['criadoPor'] as String?) ?? '',
      usuarioUid: map['usuarioUid'] as String?,
      fotoUrl: map['fotoUrl'] as String?,
    );
  }

  static Map<String, dynamic> toMap(Pessoa pessoa) {
    return {
      'nome': pessoa.nome,
      'apelido': pessoa.apelido,
      'curso': pessoa.curso,
      'turma': pessoa.turma,
      'dataNascimento': pessoa.dataNascimento,
      'criadoPor': pessoa.criadoPor,
      'usuarioUid': pessoa.usuarioUid,
      'fotoUrl': pessoa.fotoUrl,
    };
  }

  static DateTime _toDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    throw FormatException('Data inválida: $value');
  }
}
