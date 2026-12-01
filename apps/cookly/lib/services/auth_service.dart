import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Email/password authentication, plus the user's profile document.
class AuthService {
  AuthService({required this.auth, required this.firestore});

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  Stream<User?> authStateChanges() => auth.authStateChanges();

  /// Like [authStateChanges], but also fires when the profile changes
  /// (e.g. the display name set right after sign-up).
  Stream<User?> userChanges() => auth.userChanges();
  User? get currentUser => auth.currentUser;

  Future<void> signIn({required String email, required String password}) {
    return auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Creates the account and its users/{uid} profile document.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return;
    await user.updateDisplayName(name.trim());
    await user.reload(); // pushes the new name to userChanges() listeners
    await firestore.collection('users').doc(user.uid).set({
      'displayName': name.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> sendPasswordReset(String email) =>
      auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => auth.signOut();
}
