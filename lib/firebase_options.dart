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
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCHGjDFt9jZeB_0SVxR9quoyxYlCmS5EiA',
    appId: '1:894380136735:web:386269bc0662074a18782a',
    messagingSenderId: '894380136735',
    projectId: 'piramid-game-9d38f',
    authDomain: 'piramid-game-9d38f.firebaseapp.com',
    storageBucket: 'piramid-game-9d38f.firebasestorage.app',
    measurementId: 'G-M1EVZ9TPBY',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCNdpGqEGOjRn5dMTyq9YyBVznzrcvED-4',
    appId: '1:894380136735:android:6f90ce7b2f66eb2118782a',
    messagingSenderId: '894380136735',
    projectId: 'piramid-game-9d38f',
    storageBucket: 'piramid-game-9d38f.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCQirewh3xafcU6oW79LG4hkiVMMtJqc8M',
    appId: '1:894380136735:ios:d5d4f4e8d6ed72b518782a',
    messagingSenderId: '894380136735',
    projectId: 'piramid-game-9d38f',
    storageBucket: 'piramid-game-9d38f.firebasestorage.app',
    androidClientId: '894380136735-8r27hqkpvaa4aolc5ppgp0ojdmbdasb2.apps.googleusercontent.com',
    iosClientId: '894380136735-h9u4e5735r8t3eesunrt4plm49kpr3pp.apps.googleusercontent.com',
    iosBundleId: 'com.example.piramidGameIfpr',
  );
}
