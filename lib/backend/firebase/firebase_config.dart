import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future initFirebase() async {
  if (kIsWeb) {
    await Firebase.initializeApp(
        options: FirebaseOptions(
            apiKey: "AIzaSyBGFU2424O6K-m0tLFmO__6AiVD878RRhY",
            authDomain: "meubr2.firebaseapp.com",
            projectId: "meubr2",
            storageBucket: "meubr2.appspot.com",
            messagingSenderId: "532398486496",
            appId: "1:532398486496:web:1afa319f4ad95d0463f185",
            measurementId: "G-DX5EHYQB56"));
  } else {
    await Firebase.initializeApp();
  }
}
