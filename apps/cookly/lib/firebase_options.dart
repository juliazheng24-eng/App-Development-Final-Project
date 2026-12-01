// Firebase configuration for the "Cookly" Firebase project (cookly-app-9564).
//
// These values identify the Firebase project; they are not secrets.
// Access to user data is protected by Firebase Auth + firestore.rules.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Cookly is configured for web, Android and iOS only.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBHF8NByJ1up9oYpKV04oidSth7Mk80Cfc',
    appId: '1:576337462518:web:1602bb84cd8da9bf0d98d7',
    messagingSenderId: '576337462518',
    projectId: 'cookly-app-9564',
    authDomain: 'cookly-app-9564.firebaseapp.com',
    storageBucket: 'cookly-app-9564.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCK9uRfxC2wLmELDmoJXXjkKVFZKe9FS7E',
    appId: '1:576337462518:android:e58d0aeb76b140530d98d7',
    messagingSenderId: '576337462518',
    projectId: 'cookly-app-9564',
    storageBucket: 'cookly-app-9564.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDMqdKSJEhNELcciZq51UQHbOscmnUmKqQ',
    appId: '1:576337462518:ios:e9b5d906e778671e0d98d7',
    messagingSenderId: '576337462518',
    projectId: 'cookly-app-9564',
    storageBucket: 'cookly-app-9564.firebasestorage.app',
    iosBundleId: 'com.cooklyapp.cookly',
  );
}
