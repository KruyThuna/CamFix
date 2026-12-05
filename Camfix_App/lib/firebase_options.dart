// File generated for camfix-app-4fd4b.
// DO NOT EDIT MANUALLY unless updating Firebase config keys.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCWP1jpIE_jGzRFLn77uhPb3rgcOj1VjVI',
    appId: '1:53939267507:web:b51cad4562b52447f28dc6',
    messagingSenderId: '53939267507',
    projectId: 'camfix-app-4fd4b',
    authDomain: 'camfix-app-4fd4b.firebaseapp.com',
    storageBucket: 'camfix-app-4fd4b.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCWP1jpIE_jGzRFLn77uhPb3rgcOj1VjVI',
    appId: '1:53939267507:android:b51cad4562b52447f28dc6',
    messagingSenderId: '53939267507',
    projectId: 'camfix-app-4fd4b',
    storageBucket: 'camfix-app-4fd4b.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCWP1jpIE_jGzRFLn77uhPb3rgcOj1VjVI',
    appId: '1:53939267507:ios:b51cad4562b52447f28dc6',
    messagingSenderId: '53939267507',
    projectId: 'camfix-app-4fd4b',
    storageBucket: 'camfix-app-4fd4b.firebasestorage.app',
  );
}
