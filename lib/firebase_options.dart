// File generated from Firebase configuration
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
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyDxPQIfa_8eGhyoJFKX76xGSUNu9AbKC8I',
    appId: '1:250546914916:web:d1448ab6c814a7dc42c171',
    messagingSenderId: '250546914916',
    projectId: 'chattingapp-fbb0e',
    authDomain: 'chattingapp-fbb0e.firebaseapp.com',
    storageBucket: 'chattingapp-fbb0e.firebasestorage.app',
    measurementId: 'G-S7WNH6W1D1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD0MYmrc-atjeI2VB-pW6NycFbHq08roD8',
    appId: '1:250546914916:android:bd06996db4be2ed442c171',
    messagingSenderId: '250546914916',
    projectId: 'chattingapp-fbb0e',
    storageBucket: 'chattingapp-fbb0e.firebasestorage.app',
  );
}
