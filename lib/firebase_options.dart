// File generated based on your Firebase configuration
// Update this with your actual Firebase project settings

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      // For web, you need to register a web app in Firebase Console
      // and get the appId. For now, using Android config as fallback
      // TODO: Register web app in Firebase and update web config
      return android; // Fallback to Android config
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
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
    apiKey: 'AIzaSyDdZL1f6uAkEAakenA2bTV-5wkU7jQ_97o',
    appId: '1:913695120066:web:YOUR_WEB_APP_ID',
    messagingSenderId: '913695120066',
    projectId: 'campus-event-organizer-6a418',
    authDomain: 'campus-event-organizer-6a418.firebaseapp.com',
    storageBucket: 'campus-event-organizer-6a418.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDdZL1f6uAkEAakenA2bTV-5wkU7jQ_97o',
    appId: '1:913695120066:android:55475c47d87528d595b95b',
    messagingSenderId: '913695120066',
    projectId: 'campus-event-organizer-6a418',
    storageBucket: 'campus-event-organizer-6a418.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDdZL1f6uAkEAakenA2bTV-5wkU7jQ_97o',
    appId: '1:913695120066:ios:YOUR_IOS_APP_ID',
    messagingSenderId: '913695120066',
    projectId: 'campus-event-organizer-6a418',
    storageBucket: 'campus-event-organizer-6a418.firebasestorage.app',
    iosBundleId: 'com.example.campusEventOrganizer',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDdZL1f6uAkEAakenA2bTV-5wkU7jQ_97o',
    appId: '1:913695120066:macos:YOUR_MACOS_APP_ID',
    messagingSenderId: '913695120066',
    projectId: 'campus-event-organizer-6a418',
    storageBucket: 'campus-event-organizer-6a418.firebasestorage.app',
    iosBundleId: 'com.example.campusEventOrganizer',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDdZL1f6uAkEAakenA2bTV-5wkU7jQ_97o',
    appId: '1:913695120066:windows:YOUR_WINDOWS_APP_ID',
    messagingSenderId: '913695120066',
    projectId: 'campus-event-organizer-6a418',
    storageBucket: 'campus-event-organizer-6a418.firebasestorage.app',
  );
}
