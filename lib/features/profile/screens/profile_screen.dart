// [AREA ANGGOTA 2 - Diambil alih Asya] Halaman Profil Saya
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_profile_model.dart';
import '../services/profile_service.dart';
import '../widgets/profile_dialogs.dart';
import '../widgets/profile_header_section.dart';
import '../widgets/scan_summary_chart.dart';
import '../widgets/stomach_health_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Silakan login terlebih dahulu.')),
      );
    }

    final service = ProfileService();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xFFE4EEFF),
              Color(0xFFF6F9FF),
              Color(0xFFFFF8EC),
              Color(0xFFE6F0FF),
            ],
            stops: [0.0, 0.35, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<UserProfileModel>(
            stream: service.streamUserProfile(user.uid),
            builder: (context, userSnap) {
              final profile = userSnap.data ??
                  UserProfileModel.fromMap(user.uid, null);

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: Column(
                  children: [
                    // App Bar Title + Tombol Logout
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(width: 40),
                          Text(
                            'Profil Saya',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1A1D1F),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Keluar Akun',
                            onPressed: () => FirebaseAuth.instance.signOut(),
                            icon: const Icon(
                              Icons.logout_rounded,
                              size: 20,
                              color: Color(0xFF6F767E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 1. Header Avatar + Info User
                    ProfileHeaderSection(
                      name: profile.name,
                      occupation: profile.occupation,
                      age: profile.age,
                      stomachCondition: profile.stomachCondition,
                      photoUrl: user.photoURL,
                    ),
                    const SizedBox(height: 20),

                    // 2. Grafik Batang Riwayat Scan
                    StreamBuilder<ScanStatsModel>(
                      stream: service.streamScanStats(user.uid),
                      builder: (context, scanSnap) {
                        final stats = scanSnap.data ??
                            const ScanStatsModel(
                              suitable: 38,
                              caution: 16,
                              unevaluated: 7,
                            );

                        return ScanSummaryChart(
                          suitableCount: stats.suitable,
                          cautionCount: stats.caution,
                          unevaluatedCount: stats.unevaluated,
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // 3. Card Profil Kesehatan Lambung
                    StomachHealthCard(
                      triggers: profile.foodTriggers,
                      specialNote: profile.specialNote,
                      onEditTap: () async {
                        final updated =
                            await ProfileDialogs.showEditHealthDialog(
                          context,
                          currentCondition: profile.stomachCondition,
                          currentNote: profile.specialNote,
                        );
                        if (updated != null) {
                          await service.updateHealthProfile(
                            uid: profile.uid,
                            stomachCondition: updated.condition,
                            specialNote: updated.note,
                          );
                        }
                      },
                      onAddTriggerTap: () async {
                        final trigger =
                            await ProfileDialogs.showAddTriggerDialog(context);
                        if (trigger != null && trigger.isNotEmpty) {
                          await service.addTrigger(profile.uid, trigger);
                        }
                      },
                      onRemoveTrigger: (item) =>
                          service.removeTrigger(profile.uid, item),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}