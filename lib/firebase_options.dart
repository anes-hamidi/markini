// Firebase configuration file
// Replace the placeholder values with your actual Firebase project configuration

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
    apiKey: 'AIzaSyDHz2cXYgz7JorgCmOOI_r7G3SHDw7feqk',
    appId: '1:704748010395:web:f4b0f961a244ac0a1abf3e',
    messagingSenderId: '704748010395',
    projectId: 'night-3d0aa',
    authDomain: 'night-3d0aa.firebaseapp.com',
    storageBucket: 'night-3d0aa.firebasestorage.app',
    measurementId: 'G-P9Y63XG867',
  );

  // Replace these with your actual Firebase configuration from Firebase Console

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAy7qyXg-TZWAjvm4UKU-SEAguPHbRRUdE',
    appId: '1:704748010395:android:5910dde4ba6f05331abf3e',
    messagingSenderId: '704748010395',
    projectId: 'night-3d0aa',
    storageBucket: 'night-3d0aa.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDXIYOeMrD7mseLuvo1UYJMvBf9tkjmm74',
    appId: '1:704748010395:ios:5220eefc74f336ae1abf3e',
    messagingSenderId: '704748010395',
    projectId: 'night-3d0aa',
    storageBucket: 'night-3d0aa.firebasestorage.app',
    iosBundleId: 'com.example.apointement',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDXIYOeMrD7mseLuvo1UYJMvBf9tkjmm74',
    appId: '1:704748010395:ios:5220eefc74f336ae1abf3e',
    messagingSenderId: '704748010395',
    projectId: 'night-3d0aa',
    storageBucket: 'night-3d0aa.firebasestorage.app',
    iosBundleId: 'com.example.apointement',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDHz2cXYgz7JorgCmOOI_r7G3SHDw7feqk',
    appId: '1:704748010395:web:0a5ebc47912a27021abf3e',
    messagingSenderId: '704748010395',
    projectId: 'night-3d0aa',
    authDomain: 'night-3d0aa.firebaseapp.com',
    storageBucket: 'night-3d0aa.firebasestorage.app',
    measurementId: 'G-0HCN3MR12E',
  );

}