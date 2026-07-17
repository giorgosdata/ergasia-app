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
        throw UnsupportedError(
          'No iOS configuration. Add GoogleService-Info.plist.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDPlE0yyQ-unYdN_E2k8UAxcPtj2du-oXc',
    appId: '1:257131210697:android:0003b0aa3a93cc0addea18',
    messagingSenderId: '257131210697',
    projectId: 'ergasiagr-38031',
    storageBucket: 'ergasiagr-38031.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDPlE0yyQ-unYdN_E2k8UAxcPtj2du-oXc',
    appId: '1:257131210697:android:0003b0aa3a93cc0addea18',
    messagingSenderId: '257131210697',
    projectId: 'ergasiagr-38031',
    storageBucket: 'ergasiagr-38031.firebasestorage.app',
  );
}
