abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'Erro ao acessar o banco de dados remoto.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Falha na autenticação.']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Você não tem permissão para executar esta ação.']);
}

class LocalStorageFailure extends Failure {
  const LocalStorageFailure([super.message = 'Erro ao acessar o armazenamento local.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Registro não encontrado.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Ocorreu um erro inesperado.']);
}
