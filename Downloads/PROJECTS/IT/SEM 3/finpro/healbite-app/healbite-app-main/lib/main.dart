import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_data.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/main_nav_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: HealbiteApp()));
}

class HealbiteApp extends StatelessWidget {
  const HealbiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Healbite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Untuk preview langsung halaman Profil Saya tanpa login Firebase,
      // ganti sementara home: const MainNavShell(initialIndex: 2),
      home: const AuthGate(),
    );
  }
}

/// Menentukan layar awal berdasarkan status login & onboarding user
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = authSnapshot.data;
        if (user == null) {
          return const Placeholder();
        }

        // Pastikan katalog produk di Firestore sudah terisi saat user login
        AppData.seedInitialProducts();

        // Cek apakah user sudah menyelesaikan kuesioner onboarding
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, userDocSnapshot) {
            if (userDocSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (userDocSnapshot.hasError) {
              return const Scaffold(
                body: Center(
                  child: Text('Terjadi kesalahan saat memuat data pengguna.'),
                ),
              );
            }

            final data = userDocSnapshot.data?.data();
            final isCompleted = data?['isOnboardingCompleted'] == true;
            if (!isCompleted) {
              return const Placeholder();
            }

            return const MainNavShell();
          },
        );
      },
    );
  }
}
