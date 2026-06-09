/// Placeholder para Firebase Options.
///
/// ⚠️ IMPORTANTE: Este arquivo é um placeholder!
/// Para configurar o Firebase corretamente:
///
/// 1. Crie um projeto no Firebase Console (https://console.firebase.google.com)
/// 2. Instale o FlutterFire CLI: dart pub global activate flutterfire_cli
/// 3. Execute: flutterfire configure
/// 4. O comando irá gerar este arquivo automaticamente com as configurações corretas
///
/// Enquanto o Firebase não estiver configurado, o app usará estes valores vazios
/// e mostrará um aviso na tela.
library;

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions não está configurado para esta plataforma.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDiWcLt_z3JCCCxc16XUzglf3DVFc3eIeE',
    appId: '1:112932525042:web:841e149f2d3bdb3d4cd16b',
    messagingSenderId: '112932525042',
    projectId: 'escalafacil-4a5dd',
    authDomain: 'escalafacil-4a5dd.firebaseapp.com',
    storageBucket: 'escalafacil-4a5dd.firebasestorage.app',
  );

  // ⚠️ Substitua pelos valores do seu projeto Firebase

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDdvnbBmHHa5tHT0IBCNJr_H04z3RjUxJ8',
    appId: '1:112932525042:android:2327f01fe601d6af4cd16b',
    messagingSenderId: '112932525042',
    projectId: 'escalafacil-4a5dd',
    storageBucket: 'escalafacil-4a5dd.firebasestorage.app',
  );

  // ⚠️ Substitua pelos valores do seu projeto Firebase

  // ⚠️ Substitua pelos valores do seu projeto Firebase
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_STORAGE_BUCKET',
    iosBundleId: 'com.escalafacil.escalafacil',
  );
}