import 'package:find_pet/config/app_constants.dart';
import 'package:find_pet/services/facebook_sign_in_export.dart';
import 'package:find_pet/services/google_sign_in_export.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService extends ChangeNotifier {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  bool _loading = false;
  String? _error;

  bool get isLoading => _loading;
  String? get error => _error;
  User? get currentUser => _auth.currentUser;

  /// Para chat y campo usuario en Firestore (consistente con reglas de seguridad).
  String get messagingFromId {
    final User? u = currentUser;
    if (u == null) {
      return '';
    }
    if (u.email != null && u.email!.trim().isNotEmpty) {
      return u.email!.trim();
    }
    return 'anon_${u.uid}@mascotas.app';
  }

  String get displayAccountLabel {
    final User? u = currentUser;
    if (u == null) {
      return '';
    }
    if (u.isAnonymous) {
      return 'Usuario invitado';
    }
    if (u.email != null && u.email!.trim().isNotEmpty) {
      return u.email!.trim();
    }
    return 'Usuario';
  }

  String? get profilePhotoUrl => currentUser?.photoURL;

  Stream<User?> authChanges() => _auth.authStateChanges();

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'No se pudo iniciar sesion';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> registerWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'No se pudo registrar';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signInWithGoogle() async {
    _setLoading(true);
    _error = null;
    try {
      await signInWithGoogleFirebase();
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? e.code;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signInWithFacebook() async {
    if (!kIsWeb && !AppConstants.hasFacebookAppIdConfigured) {
      _error =
          'Configura Facebook en Android (strings.xml y app_constants). '
          'Ver CONEXION_FIREBASE.md.';
      notifyListeners();
      return;
    }

    _setLoading(true);
    _error = null;
    try {
      await signInWithFacebookFirebase();
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? e.code;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    try {
      await FacebookAuth.instance.logOut();
    } catch (_) {}
    await _auth.signOut();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> updateProfilePhoto(String photoUrl) async {
    final User? user = currentUser;
    if (user == null) {
      return;
    }

    await user.updatePhotoURL(photoUrl);
    await user.reload();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
