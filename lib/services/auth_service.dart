import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static User? get currentUser => _auth.currentUser;

  /// Sign in with email + password
  static Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Create account (or link an anonymous session if present)
  static Future<UserCredential> signUpOrLinkIfAnonymous(
      String email,
      String password, {
        String? displayName,
      }) async {
    final cred = EmailAuthProvider.credential(
      email: email.trim(),
      password: password,
    );
    final user = _auth.currentUser;

    UserCredential res;
    if (user != null && user.isAnonymous) {
      res = await user.linkWithCredential(cred);
    } else {
      res = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    }

    if (displayName != null && displayName.trim().isNotEmpty) {
      await res.user?.updateDisplayName(displayName.trim());
    }
    return res;
  }

  /// Send password reset email
  static Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  static Future<void> signOut() => _auth.signOut();
}