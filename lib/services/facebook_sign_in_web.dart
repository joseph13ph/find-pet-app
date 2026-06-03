import 'package:firebase_auth/firebase_auth.dart';

Future<UserCredential> signInWithFacebookFirebase() {
  final FacebookAuthProvider provider = FacebookAuthProvider();
  provider.addScope('email');
  provider.setCustomParameters(<String, String>{'display': 'popup'});
  return FirebaseAuth.instance.signInWithPopup(provider);
}
