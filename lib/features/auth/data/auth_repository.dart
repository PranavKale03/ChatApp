import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';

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
    _ => 'Something went wrong. Try again in a moment.',
  });

  final String message;
}

class AuthRepository {
  AuthRepository(this._auth, this._firestore, {this._googleClientId});

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final String? _googleClientId;
  Future<void>? _googleReady;

  Stream<User?> watchUser() => _auth.authStateChanges();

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
    final user = credential.user!;
    final now = DateTime.now();
    // The session may create a profile named after the email at the same time.
    // Writing the whole profile here means the chosen name always wins.
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(
          UserProfile(
            id: user.uid,
            name: name.trim(),
            email: email.trim().toLowerCase(),
            createdAt: now,
            lastActive: now,
            isOnline: true,
          ).toJson(),
        );
  });

  /// Returns false when the user closes the Google sheet without choosing.
  Future<bool> signInWithGoogle() async {
    try {
      final google = GoogleSignIn.instance;
      await (_googleReady ??= google.initialize(clientId: _googleClientId));
      final account = await google.authenticate();
      await _guard(
        () => _auth.signInWithCredential(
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
