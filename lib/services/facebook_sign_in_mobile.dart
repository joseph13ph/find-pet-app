import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

Future<UserCredential> signInWithFacebookFirebase() async {
  final LoginResult result = await FacebookAuth.instance.login(
    permissions: <String>['email', 'public_profile'],
  );

  if (result.status == LoginStatus.cancelled) {
    throw FirebaseAuthException(
      code: 'facebook-login-cancelled',
      message: 'Inicio de sesion con Facebook cancelado',
    );
  }

  if (result.status != LoginStatus.success || result.accessToken == null) {
    throw FirebaseAuthException(
      code: 'facebook-login-failed',
      message: 'No se pudo obtener el token de Facebook',
    );
  }

  final String token = result.accessToken!.tokenString;
  final OAuthCredential credential = FacebookAuthProvider.credential(token);
  return FirebaseAuth.instance.signInWithCredential(credential);
}
