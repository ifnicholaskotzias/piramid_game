import 'package:firebase_auth/firebase_auth.dart';

import 'auth_service.dart';

AuthAccount? accountFromFirebaseUser(User? user) {
  if (user == null) return null;
  final provider = user.providerData.isNotEmpty ? user.providerData.first.providerId : 'password';
  return AuthAccount(
    uid: user.uid,
    email: user.email,
    displayName: user.displayName,
    photoUrl: user.photoURL,
    provider: provider,
  );
}

AuthException authExceptionFromFirebase(FirebaseAuthException e) {
  final message = switch (e.code) {
    'email-already-in-use' => 'Já existe uma conta com esse e-mail.',
    'invalid-email' => 'E-mail inválido.',
    'weak-password' => 'A senha é muito fraca. Use pelo menos 6 caracteres.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' =>
      'E-mail ou senha incorretos.',
    'user-disabled' => 'Esta conta foi desativada.',
    'too-many-requests' => 'Muitas tentativas. Aguarde um pouco e tente novamente.',
    'network-request-failed' => 'Sem conexão. Verifique sua internet.',
    'operation-not-allowed' => 'Este método de login não está habilitado no Firebase.',
    'popup-closed-by-user' ||
    'cancelled-popup-request' ||
    'canceled' ||
    'web-context-canceled' =>
      'Login cancelado.',
    'account-exists-with-different-credential' =>
      'Já existe uma conta com este e-mail usando outro método de login.',
    _ => 'Erro de autenticação (${e.code}).',
  };
  return AuthException(message, code: e.code);
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  AuthAccount? get currentAccount => accountFromFirebaseUser(_auth.currentUser);

  @override
  Stream<AuthAccount?> get authStateChanges =>
      _auth.authStateChanges().map(accountFromFirebaseUser);

  @override
  Future<AuthAccount> createUserWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return accountFromFirebaseUser(credential.user)!;
    } on FirebaseAuthException catch (e) {
      throw authExceptionFromFirebase(e);
    }
  }

  @override
  Future<AuthAccount> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return accountFromFirebaseUser(credential.user)!;
    } on FirebaseAuthException catch (e) {
      throw authExceptionFromFirebase(e);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
