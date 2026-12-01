
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/home_header_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Text('Sesi berakhir, silakan login ulang.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snapshot) {

            // Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Error
            if (snapshot.hasError) {
              return const Center(
                child: Text('Gagal memuat data pengguna.'),
              );
            }

            // Ambil data Firestore
            final data = snapshot.data?.data() ?? <String, dynamic>{};

            final userName = (data['name'] ?? 'Kinan').toString();

            final stomachCondition =
                (data['stomachCondition'] ?? 'GERD').toString();

            final foodTriggers = List<String>.from(
              data['foodTriggers'] ?? <String>[],
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: HomeHeaderBanner(
                userName: userName,
                stomachCondition: stomachCondition,
                foodTriggers: foodTriggers,
              ),
            );
          },
        ),
      ),
    );
  }
}
