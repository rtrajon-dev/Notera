// GENERATED FILE — PLACEHOLDER.
//
// Replace this file by running:
//
//   flutterfire configure
//
// That command (from the FlutterFire CLI) connects the app to your Firebase
// project and regenerates this file with the real API keys/app IDs for every
// platform. The placeholder values below let the project compile, but Firebase
// will NOT connect until you run `flutterfire configure`.
//
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart'
    show FirebaseOptions;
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
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform. '
          'Run `flutterfire configure` to generate real values.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA-dgJSyBbLhv2YahLDB3YF8i5EUmuJCrE',
    appId: '1:110655660784:web:a1ba95125d96adebe55835',
    messagingSenderId: '110655660784',
    projectId: 'notera-d3779',
    authDomain: 'notera-d3779.firebaseapp.com',
    storageBucket: 'notera-d3779.firebasestorage.app',
    measurementId: 'G-WWEC5SQXCF',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBhWuNZdVr61Lwt2URrG1xr-JbAp4G5bMQ',
    appId: '1:110655660784:android:ccc360a98377831de55835',
    messagingSenderId: '110655660784',
    projectId: 'notera-d3779',
    storageBucket: 'notera-d3779.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME',
    iosBundleId: 'com.example.notera',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME',
    iosBundleId: 'com.example.notera',
  );
}
