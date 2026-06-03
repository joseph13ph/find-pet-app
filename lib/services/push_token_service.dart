import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class PushTokenService {
  PushTokenService(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tokens =>
      _firestore.collection('user_tokens');

  Future<void> syncTokenForUser({
    required String email,
    required String uid,
  }) async {
    if (email.trim().isEmpty || uid.trim().isEmpty || kIsWeb) {
      return;
    }

    try {
      final String? token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.trim().isEmpty) {
        return;
      }

      await _tokens.doc(uid).set(<String, dynamic>{
        'email': email.trim(),
        'fcmToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      FirebaseMessaging.instance.onTokenRefresh.listen((String newToken) async {
        await _tokens.doc(uid).set(<String, dynamic>{
          'fcmToken': newToken,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });
    } catch (_) {
      // Sin token no se pueden enviar pushes remotas; las locales siguen funcionando.
    }
  }
}
