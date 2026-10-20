import '../../core/result/failure.dart';

class CredenciaisValidator {
  CredenciaisValidator._();

  static const int tamanhoMinimoSenha = 6;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static ValidationFailure? validarEmail(String email) {
    if (email.trim().isEmpty) {
      return const ValidationFailure('Informe o e-mail.');
    }
    if (!_emailRegex.hasMatch(email.trim())) {
      return const ValidationFailure('Informe um e-mail válido.');
    }
    return null;
  }

  static ValidationFailure? validarSenha(String senha) {
    if (senha.isEmpty) {
      return const ValidationFailure('Informe a senha.');
    }
    if (senha.length < tamanhoMinimoSenha) {
      return const ValidationFailure(
        'A senha deve ter pelo menos $tamanhoMinimoSenha caracteres.',
      );
    }
    return null;
  }

  static ValidationFailure? validar(String email, String senha) {
    return validarEmail(email) ?? validarSenha(senha);
  }
}
