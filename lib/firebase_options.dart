import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Connection settings for the Firebase project "padelrent-me".
/// These identify the project and are not secrets: firestore.rules decide who
/// can read or change data.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => throw UnsupportedError(
        'Firebase is set up for Android, iOS and web.',
      ),
    };
  }

  static const web = FirebaseOptions(
    apiKey: 'AIzaSyDqrX5_d4jXWaxar3Y_-INkgQYgbOBK8Mk',
    appId: '1:601977157628:web:5c2d9013af46de0f1b6479',
    messagingSenderId: '601977157628',
    projectId: 'padelrent-me',
    authDomain: 'padelrent-me.firebaseapp.com',
    storageBucket: 'padelrent-me.firebasestorage.app',
  );

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyBdKuZf8tLsPbvFtOcStE-eGfeK8nbVbS8',
    appId: '1:601977157628:android:9e84f7b69b274ce31b6479',
    messagingSenderId: '601977157628',
    projectId: 'padelrent-me',
    storageBucket: 'padelrent-me.firebasestorage.app',
  );

  static const ios = FirebaseOptions(
    apiKey: 'AIzaSyBR6ztW5nBLGWLuTtlL08ASFTimcaqC_9w',
    appId: '1:601977157628:ios:4c59b14a16c656721b6479',
    messagingSenderId: '601977157628',
    projectId: 'padelrent-me',
    storageBucket: 'padelrent-me.firebasestorage.app',
    iosBundleId: 'com.padelrental.padelRental',
  );
}
