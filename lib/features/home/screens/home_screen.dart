import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../profile/models/user_profile_model.dart';
import '../../profile/services/profile_service.dart';
import '../widgets/daily_trigger_reminder.dart';
import '../widgets/home_header_banner.dart';
import '../widgets/recent_scans_section.dart';
import '../widgets/safe_food_recommendations.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onNavigateToScan;

  const HomeScreen({
    super.key,
    this.onNavigateToScan,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Silakan login terlebih dahulu.')),
      );
    }

    final profileService = ProfileService();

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
          bottom: false,
          child: StreamBuilder<UserProfileModel>(
            stream: profileService.streamUserProfile(user.uid),
            builder: (context, snapshot) {
              final profile =
                  snapshot.data ?? UserProfileModel.fromMap(user.uid, null);

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header Banner Biru + Maskot
                    HomeHeaderBanner(
                      userName: profile.name,
                      stomachCondition: profile.stomachCondition,
                      foodTriggers: profile.foodTriggers,
                    ),
                    const SizedBox(height: 18),

                    // 3. Pengingat Pemicu Pribadi User
                    DailyTriggerReminder(
                      triggers: profile.foodTriggers,
                    ),
                    const SizedBox(height: 22),

                    // 4. Rekomendasi Makanan Ramah Lambung
                    const SafeFoodRecommendations(),
                    const SizedBox(height: 22),

                    // 5. Riwayat Scan Terakhir 
                    RecentScansSection(uid: user.uid),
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