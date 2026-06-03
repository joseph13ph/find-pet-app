import 'package:firebase_auth/firebase_auth.dart';

Future<UserCredential> signInWithGoogleFirebase() {
  final GoogleAuthProvider provider = GoogleAuthProvider();
  provider.addScope('email');
  provider.setCustomParameters(<String, String>{'prompt': 'select_account'});
  return FirebaseAuth.instance.signInWithPopup(provider);
}
