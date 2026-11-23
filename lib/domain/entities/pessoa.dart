class Pessoa {
  final String? id;
  final String nome;
  final String? apelido;
  final String curso;
  final int turma;
  final DateTime dataNascimento;

  final String criadoPor;

  final String? usuarioUid;
  final String? fotoUrl;

  const Pessoa({
    this.id,
    required this.nome,
    this.apelido,
    required this.curso,
    required this.turma,
    required this.dataNascimento,
    required this.criadoPor,
    this.usuarioUid,
    this.fotoUrl,
  });

  bool get temApelido => apelido != null && apelido!.trim().isNotEmpty;

  Pessoa copyWith({
    String? id,
    String? nome,
    String? apelido,
    String? curso,
    int? turma,
    DateTime? dataNascimento,
    String? criadoPor,
    String? usuarioUid,
    String? fotoUrl,
    bool limparUsuarioUid = false,
    bool limparFotoUrl = false,
  }) {
    return Pessoa(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      apelido: apelido ?? this.apelido,
      curso: curso ?? this.curso,
      turma: turma ?? this.turma,
      dataNascimento: dataNascimento ?? this.dataNascimento,
      criadoPor: criadoPor ?? this.criadoPor,
      usuarioUid: limparUsuarioUid ? null : (usuarioUid ?? this.usuarioUid),
      fotoUrl: limparFotoUrl ? null : (fotoUrl ?? this.fotoUrl),
    );
  }
}
