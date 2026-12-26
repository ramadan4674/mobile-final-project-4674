import '../firebase_options.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth? auth;
  AuthProvider(this.auth) : user = auth?.currentUser;
  User? user;
  bool busy = false;
  String? error;
  Future<void>? googleReady;
  Future<bool> perform(Future<void> Function(FirebaseAuth) action) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      if (auth == null) {
        error = 'setup';
        return false;
      }
      await action(auth!);
      user = auth!.currentUser;
      return true;
    } on FirebaseAuthException catch (e) {
      error = switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'credentials',
        'email-already-in-use' => 'taken',
        'invalid-email' => 'invalid',
        'weak-password' => 'weak',
        'network-request-failed' => 'offline',
        'operation-not-allowed' => 'setup',
        'too-many-requests' => 'slow',
        _ => 'auth_error',
      };
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) error = 'google_error';
    } catch (_) {
      error = 'auth_error';
    } finally {
      busy = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> login(String email, String password) => perform((a) async {
    await a.signInWithEmailAndPassword(email: email.trim(), password: password);
  });
  Future<bool> register(String name, String email, String password) =>
      perform((a) async {
        final result = await a.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await result.user!.updateDisplayName(name.trim());
      });
  Future<bool> google() => perform((a) async {
    if (kIsWeb) {
      await a.signInWithPopup(GoogleAuthProvider());
      return;
    }
    final google = GoogleSignIn.instance;
    await (googleReady ??= google.initialize(
      serverClientId: DefaultFirebaseOptions.serverClientId,
    ));
    final account = await google.authenticate();
    await a.signInWithCredential(
      GoogleAuthProvider.credential(idToken: account.authentication.idToken),
    );
  });
  Future<bool> logout() => perform((a) => a.signOut());
  Future<bool> reset(String email) =>
      perform((a) => a.sendPasswordResetEmail(email: email.trim()));
}
