import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gymapp/pages/workout_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../pages/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 3. Inicializamos Firebase (¡Aquí pegas tus datos!)
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyB5X2Xw1sURd6lzJn9u0nUbclrttu087VA",
      authDomain: "gymapp-d0819.firebaseapp.com",
      projectId: "gymapp-d0819",
      storageBucket: "gymapp-d0819.firebasestorage.app",
      messagingSenderId: "413209884258",
      appId: "1:413209884258:web:1336a88653ffa2b53fc33b",
      measurementId: "G-LRZKSZNBDV"
    ),
  );

  runApp(const GymApp());
}

class GymApp extends StatelessWidget {
  const GymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gym Tracker',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return const WorkoutScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}