import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'auth_service.dart';
import 'firebase_auth_service.dart';

class FirebaseGoogleAuthService implements GoogleAuthService {
  FirebaseGoogleAuthService([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Future<AuthAccount> signIn() async {
    try {
      final provider = GoogleAuthProvider();
      final credential = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);
      final account = accountFromFirebaseUser(credential.user);
      if (account == null) {
        throw const AuthException('Não foi possível entrar com a conta Google.');
      }
      return account;
    } on FirebaseAuthException catch (e) {
      throw authExceptionFromFirebase(e);
    }
  }
}
