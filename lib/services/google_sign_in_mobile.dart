import 'package:find_pet/config/app_constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

Future<UserCredential> signInWithGoogleFirebase() async {
  final GoogleSignIn signIn = GoogleSignIn(
    scopes: const <String>['email', 'profile'],
    serverClientId: AppConstants.hasGoogleWebClientConfigured
        ? AppConstants.googleWebClientId
        : null,
  );

  final GoogleSignInAccount? account = await signIn.signIn();
  if (account == null) {
    throw FirebaseAuthException(
      code: 'google-sign-in-aborted',
      message: 'Inicio con Google cancelado',
    );
  }

  final GoogleSignInAuthentication auth = await account.authentication;
  final OAuthCredential credential = GoogleAuthProvider.credential(
    accessToken: auth.accessToken,
    idToken: auth.idToken,
  );
  return FirebaseAuth.instance.signInWithCredential(credential);
}
