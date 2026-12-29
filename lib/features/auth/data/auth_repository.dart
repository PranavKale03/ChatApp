import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// A sign-in problem described in words the user can act on.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  factory AuthFailure.fromCode(String code) => AuthFailure(switch (code) {
    'user-not-found' || 'wrong-password' || 'invalid-credential' =>
      "That email and password don't match. Check them and try again.",
    'invalid-email' => "That email address isn't valid.",
    'email-already-in-use' =>
      'An account already uses this email. Sign in instead.',
    'weak-password' => 'Choose a stronger password.',
    'too-many-requests' => 'Too many attempts. Wait a few minutes, then retry.',
    'network-request-failed' => "You're offline. Reconnect and try again.",
    'user-disabled' => 'This account has been turned off.',
    'user-mismatch' =>
      "That's a different Google account. Choose the one you signed in with.",
    _ => 'Something went wrong. Try again in a moment.',
  });

  final String message;
}

class AuthRepository {
  AuthRepository(this._auth, {this._googleClientId});

  final FirebaseAuth _auth;
  final String? _googleClientId;
  Future<void>? _googleReady;

  /// Also reports changes to the account, such as a confirmed email.
  Stream<User?> watchUser() => _auth.userChanges();

  Future<void> signIn({required String email, required String password}) =>
      _guard(
        () => _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        ),
      );

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    // The account exists now. The next screen can send the email again, so
    // nothing past this point may look like a failed sign-up.
    try {
      await credential.user!.updateDisplayName(name.trim());
      await credential.user!.sendEmailVerification();
    } on FirebaseException catch (error, stack) {
      log('Sign-up was incomplete', error: error, stackTrace: stack);
    }
  });

  Future<void> sendVerification() =>
      _guard(() async => _auth.currentUser?.sendEmailVerification());

  /// Asks the server whether the email is confirmed. [watchUser] then reports
  /// the change.
  Future<bool> checkVerified() async {
    var isVerified = false;
    await _guard(() async {
      final user = _auth.currentUser;
      // The security rules read the token, so it must be renewed before the
      // app sees a verified user and starts loading.
      final token = await user?.getIdTokenResult(true);
      isVerified = token?.claims?['email_verified'] == true;
      if (isVerified) await user!.reload();
    });
    return isVerified;
  }

  /// Returns false when the user closes the Google sheet without choosing.
  Future<bool> signInWithGoogle() => _withGoogle(_auth.signInWithCredential);

  /// Whether the account has a password, rather than only Google.
  bool get usesPassword =>
      _auth.currentUser?.providerData.any(
        (provider) => provider.providerId == EmailAuthProvider.PROVIDER_ID,
      ) ??
      true;

  Future<bool> confirmPassword(String password) async {
    final user = _auth.currentUser!;
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      );
      return true;
    } on FirebaseAuthException catch (error) {
      if (const {'wrong-password', 'invalid-credential'}.contains(error.code)) {
        throw const AuthFailure("That password isn't right. Try again.");
      }
      throw AuthFailure.fromCode(error.code);
    }
  }

  /// Returns false when the user closes the Google sheet without choosing.
  Future<bool> confirmWithGoogle() =>
      _withGoogle(_auth.currentUser!.reauthenticateWithCredential);

  /// Only the sign-in itself. Erase the person's data first, while they may.
  Future<void> deleteAccount() async {
    await _guard(_auth.currentUser!.delete);
    if (_googleReady != null) await GoogleSignIn.instance.signOut();
  }

  Future<bool> _withGoogle(
    Future<void> Function(AuthCredential credential) use,
  ) async {
    try {
      final google = GoogleSignIn.instance;
      await (_googleReady ??= google.initialize(clientId: _googleClientId));
      final account = await google.authenticate();
      await _guard(
        () => use(
          GoogleAuthProvider.credential(
            idToken: account.authentication.idToken,
          ),
        ),
      );
      return true;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return false;
      _googleReady = null;
      throw const AuthFailure(
        "Google sign-in didn't work. Try again or use your email.",
      );
    }
  }

  /// Succeeds for unknown emails too, so no one can test who has an account.
  Future<void> sendPasswordReset(String email) => _guard(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') rethrow;
    }
  });

  Future<void> signOut() async {
    if (_googleReady != null) await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (error) {
      throw AuthFailure.fromCode(error.code);
    }
  }
}
