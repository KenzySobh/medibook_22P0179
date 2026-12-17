import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart'; // created by: flutterfire configure
import 'app.dart'; // MediBookApp

Future<void> main() async {
  // Needed before any plugin (Firebase) is used.
  WidgetsFlutterBinding.ensureInitialized();

  // Connect the app to YOUR Firebase project.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const StartApp());
}

/// Temporary app: only proves that Flutter + Firebase are set up.
/// It will be replaced by MediBookApp in Step 1.8.
class StartApp extends StatelessWidget {
  const StartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediBook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('MediBook'),
          backgroundColor: const Color(0xFF00897B),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_hospital,
                size: 72,
                color: Color(0xFF00897B),
              ),
              const SizedBox(height: 12),
              const Text('Student ID: 22P0179', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text('Firebase connected: ${Firebase.apps.isNotEmpty}'),
            ],
          ),
        ),
      ),
    );
  }
}
