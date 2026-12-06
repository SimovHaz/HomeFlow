import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/firebase/firebase_providers.dart';

/// Google sign-in, bridged into Firebase Auth.
///
/// Google is the only provider: it's free on the Spark plan and works for
/// sideloaded builds. (Apple needs a paid developer account; phone auth needs
/// Blaze for SMS.)
class AuthRepository {
  AuthRepository(this._auth, this._google, {this.iosClientId});

  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  /// From `DefaultFirebaseOptions.currentPlatform.iosClientId`. Android reads
  /// its web client id from google-services.json instead.
  final String? iosClientId;

  Future<void>? _init;

  Future<void> _ensureInitialized() => _init ??= _google.initialize(
    clientId: defaultTargetPlatform == TargetPlatform.iOS ? iosClientId : null,
  );

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Returns false if the user cancelled.
  Future<bool> signInWithGoogle() async {
    await _ensureInitialized();
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
    final idToken = account.authentication.idToken;
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    return true;
  }

  Future<void> signOut() async {
    await _ensureInitialized();
    await _google.signOut();
    await _auth.signOut();
  }
}

/// Overridden in main() with the platform's iOS client id.
final iosClientIdProvider = Provider<String?>((ref) => null);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(firebaseAuthProvider),
    GoogleSignIn.instance,
    iosClientId: ref.watch(iosClientIdProvider),
  ),
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);
