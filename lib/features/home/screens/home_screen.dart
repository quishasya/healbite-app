import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../profile/models/user_profile_model.dart';
import '../../profile/services/profile_service.dart';
import '../../scanner/providers/scan_history_provider.dart';

import '../widgets/weekly_scan_card.dart';
import '../widgets/home_header_banner.dart';
import '../widgets/recent_scans_section.dart';
import '../widgets/safe_food_recommendations.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onNavigateToScan;

  const HomeScreen({super.key, this.onNavigateToScan});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Silakan login terlebih dahulu.')),
      );
    }

    final profileService = ProfileService();
    final scanHistoryProvider = ScanHistoryProvider();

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
                    // 1. Header Banner
                    HomeHeaderBanner(
                      userName: profile.name,
                      stomachCondition: profile.stomachCondition,
                      foodTriggers: profile.foodTriggers,
                    ),

                    const SizedBox(height: 18),

                    // 2. Total Scan
                    StreamBuilder<int>(
                      stream: scanHistoryProvider.watchTotalScanCount(user.uid),
                      builder: (context, scanSnapshot) {
                        final totalScanCount = scanSnapshot.data ?? 0;

                        return WeeklyScanCard(
                          totalScanCount: totalScanCount,
                          friendlyPercentage: 0,
                          onTap: onNavigateToScan,
                        );
                      },
                    ),

                    const SizedBox(height: 22),

                    // 3. Rekomendasi Makanan
                    SafeFoodRecommendations(
                      stomachCondition: profile.stomachCondition,
                    ),

                    const SizedBox(height: 22),

                    // 4. Riwayat Scan Terakhir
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
