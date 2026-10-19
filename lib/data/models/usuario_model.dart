import '../../domain/entities/usuario.dart';
import '../services/auth_service.dart';

class UsuarioMapper {
  UsuarioMapper._();

  static Usuario fromAccount(AuthAccount account) {
    final email = account.email ?? '';
    final nomeDoEmail = email.contains('@') ? email.split('@').first : email;
    final displayName = account.displayName?.trim() ?? '';
    return Usuario(
      uid: account.uid,
      email: email,
      nome: displayName.isNotEmpty ? displayName : nomeDoEmail,
      foto: account.photoUrl,
      provider: account.provider,
    );
  }

  static Map<String, dynamic> toMap(Usuario usuario) {
    return {
      'nome': usuario.nome,
      'email': usuario.email,
      'foto': usuario.foto,
      'provider': usuario.provider,
    };
  }
}
