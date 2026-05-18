import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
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
    apiKey: 'AIzaSyCsINlspF-8L-yDTAtBUSp2LTAOawQf_qA',
    appId: '1:1093939074413:android:b28f1937366b99ccbc3664',
    messagingSenderId: '1093939074413',
    projectId: 'daily-ieltsa-88449',
    storageBucket: 'daily-ieltsa-88449.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCaC5kQ5LcLeBW5W-2pCEsAdD2b67wlgRc',
    appId: '1:1093939074413:ios:ef6a08d1bb9e27d3bc3664',
    messagingSenderId: '1093939074413',
    projectId: 'daily-ieltsa-88449',
    storageBucket: 'daily-ieltsa-88449.firebasestorage.app',
    iosBundleId: 'com.trinhquocthang.ieltslearning',
  );
}
