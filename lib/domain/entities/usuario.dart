class Usuario {
  final String uid;
  final String email;
  final String nome;
  final String? foto;
  final String provider;

  const Usuario({
    required this.uid,
    required this.email,
    required this.nome,
    this.foto,
    required this.provider,
  });
}
