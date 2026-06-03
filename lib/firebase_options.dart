import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Sustituye los valores con los de Firebase Console (Project settings).
/// Recomendado: ejecutar `dart pub global activate flutterfire_cli` y luego `flutterfire configure`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Plataforma no soportada. Usa Web o Android.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA3rj5Lxs_cJuwk26esD2pJcTrUkictqis',
    appId: '1:958756408568:web:f7b771950a41826685bf0d',
    messagingSenderId: '958756408568',
    projectId: 'mascotas-perdidas-38392',
    storageBucket: 'mascotas-perdidas-38392.firebasestorage.app',
    authDomain: 'mascotas-perdidas-38392.firebaseapp.com',
    measurementId: 'G-CDLQZPZH9Z',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCwFQ_M57izq9mTNaw0weRigtsAS5gWJWI',
    appId: '1:958756408568:android:4561dc4def10467885bf0d',
    messagingSenderId: '958756408568',
    projectId: 'mascotas-perdidas-38392',
    storageBucket: 'mascotas-perdidas-38392.firebasestorage.app',
  );
}
