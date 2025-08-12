import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'

show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      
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
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBaFLDnn4je0B8yRH5dcp4DuVPZut2gG6c',
    appId: '1:482365364852:web:f1183fd29f4e17362b8f21',
    messagingSenderId: '1019533467704',
    projectId: 'iti-summer-31a04',
    storageBucket: 'iti-cairo-univ-summer.firebasestorage.app',
    authDomain: 'iti-summer-31a04.firebaseapp.com',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBaFLDnn4je0B8yRH5dcp4DuVPZut2gG6c',
    appId: '1:482365364852:web:f1183fd29f4e17362b8f21',
    messagingSenderId: '1019533467704',
    projectId: 'iti-summer-31a04',
    storageBucket: 'iti-cairo-univ-summer.firebasestorage.app',
    authDomain: 'iti-summer-31a04.firebaseapp.com',
  );
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBaFLDnn4je0B8yRH5dcp4DuVPZut2gG6c',
    appId: '1:482365364852:web:f1183fd29f4e17362b8f21',
    messagingSenderId: '1019533467704',
    projectId: 'iti-summer-31a04',
    storageBucket: 'iti-cairo-univ-summer.firebasestorage.app',
    authDomain: 'iti-summer-31a04.firebaseapp.com',
  );
}