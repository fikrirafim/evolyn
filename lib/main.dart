
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'features/authentication/presentation/pages/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Firebase Authentication Emulator
  await FirebaseAuth.instance.useAuthEmulator(
    '127.0.0.1',
    9099,
  );

  // Cloud Firestore Emulator
  FirebaseFirestore.instance.useFirestoreEmulator(
    '127.0.0.1',
    8080,
  );

  runApp(
    const ProviderScope(
      child: EvolynApp(),
    ),
  );
}

class EvolynApp extends StatelessWidget {
  const EvolynApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Evolyn',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF171927),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA68AF0),
          brightness: Brightness.dark,
        ),
      ),
      home: const AuthGate(),
    );
  }
}
