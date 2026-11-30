// Configuración del proyecto Firebase "calendar-8adc2".
// Para regenerarla: flutterfire configure --project=calendar-8adc2

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static const String projectId = 'calendar-8adc2';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Plataforma no configurada. Ejecuta flutterfire configure.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAqKdbOo6rC1LS5FDQh5E0V29-A26Y0r1s',
    appId: '1:991820392426:web:eb7531acfd7ee377873493',
    messagingSenderId: '991820392426',
    projectId: 'calendar-8adc2',
    authDomain: 'calendar-8adc2.firebaseapp.com',
    storageBucket: 'calendar-8adc2.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCoUzNq84fM4rmLwsic-DbtIuUU3WXQ4hI',
    appId: '1:991820392426:android:a99e63ceb7f86c20873493',
    messagingSenderId: '991820392426',
    projectId: 'calendar-8adc2',
    storageBucket: 'calendar-8adc2.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCfw7W7yUW-BaBmjvRp0eHK9bN_d9J3alI',
    appId: '1:991820392426:ios:3716db42d917e8d4873493',
    messagingSenderId: '991820392426',
    projectId: 'calendar-8adc2',
    storageBucket: 'calendar-8adc2.firebasestorage.app',
    iosBundleId: 'com.calendar.calendarioOnline',
  );
}
