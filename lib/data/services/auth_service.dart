class AuthAccount {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  final String provider;

  const AuthAccount({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    required this.provider,
  });
}

class AuthException implements Exception {
  final String message;
  final String? code;

  const AuthException(this.message, {this.code});

  @override
  String toString() => 'AuthException($code): $message';
}

abstract class AuthService {
  AuthAccount? get currentAccount;

  Stream<AuthAccount?> get authStateChanges;

  Future<AuthAccount> createUserWithEmail({required String email, required String password});

  Future<AuthAccount> signInWithEmail({required String email, required String password});

  Future<void> signOut();
}

abstract class GoogleAuthService {
  Future<AuthAccount> signIn();
}
