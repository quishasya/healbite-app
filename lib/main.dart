
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:healbite_app/core/widgets/main_nav_shell.dart';
import 'package:healbite_app/features/auth/screens/splash_screen.dart';
import 'package:healbite_app/features/onboarding/screens/onboarding_screen.dart';

import 'core/constants/app_data.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyDEZqNZ93cfJMS44I2hjc5ER8XtSyk5Fqw",
          authDomain: "healbite-app.firebaseapp.com",
          projectId: "healbite-app",
          storageBucket: "healbite-app.firebasestorage.app",
          messagingSenderId: "165569758599",
          appId: "1:165569758599:web:d0a87f36f0317bf6e0ff22",
          measurementId: "G-PCM23ENV1M",
        ),
      );
    } else {
      await Firebase.initializeApp();
    }

    runApp(
      const ProviderScope(
        child: HealbiteApp(),
      ),
    );
  } catch (e) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Firebase Initialization Error:\n$e',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HealbiteApp extends StatelessWidget {
  const HealbiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Healbite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {

        // Menunggu status autentikasi
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = authSnapshot.data;

        // User belum login
        if (user == null) {
          return const SplashScreen();
        }

        // User sudah login, cek dokumen Firestore
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, userDocSnapshot) {

            // Menunggu data user
            if (userDocSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            // Jika terjadi error
            if (userDocSnapshot.hasError) {
              return const Scaffold(
                body: Center(
                  child: Text(
                    'Terjadi kesalahan saat memuat data pengguna.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            // Dokumen user belum tersedia
            if (!userDocSnapshot.hasData ||
                !userDocSnapshot.data!.exists) {
              return const OnboardingScreen();
            }

            final data = userDocSnapshot.data!.data();

            // Cek status onboarding
            final isCompleted =
                data?['isOnboardingCompleted'] == true;

            if (!isCompleted) {
              return const OnboardingScreen();
            }

            // User sudah login dan menyelesaikan onboarding
            return const MainNavShell();
          },
        );
      },
    );
  }
}
