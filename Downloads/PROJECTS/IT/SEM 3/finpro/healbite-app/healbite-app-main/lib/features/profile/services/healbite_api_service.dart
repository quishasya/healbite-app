// lib/features/profile/services/healbite_api_service.dart
// Stub REST API Client untuk integrasi backend HealBite.

import '../models/user_profile_model.dart';

class ScanEvaluationSummary {
  final int suitableCount;
  final int attentionCount;
  final int unevaluatedCount;

  const ScanEvaluationSummary({
    required this.suitableCount,
    required this.attentionCount,
    required this.unevaluatedCount,
  });
}

class HealBiteApiService {
  final String baseUrl;

  const HealBiteApiService({
    this.baseUrl = 'https://api.healbite.id/v1',
  });

  /// Mengambil ringkasan grafik evaluasi scan (Berpotensi Cocok, Perlu diperhatikan, Belum dievaluasi).
  Future<ScanEvaluationSummary> fetchScanEvaluationSummary({
    required String uid,
    String? idToken,
  }) async {
    // TODO (Rekan Tim - Backend API):
    // GET $baseUrl/users/$uid/scan-summary?range=30d
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return const ScanEvaluationSummary(
      suitableCount: 38,
      attentionCount: 16,
      unevaluatedCount: 8,
    );
  }

  Future<List<ScanHistoryItem>> fetchScanHistory({
    required String uid,
    String? idToken,
  }) async {
    // TODO (Rekan Tim - Backend API):
    // GET $baseUrl/users/$uid/scan-history
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return ScanHistoryItem.mockList();
  }

  Future<void> syncUserProfile({
    required UserProfileModel profile,
    String? idToken,
  }) async {
    // TODO (Rekan Tim - Backend API):
    // PUT $baseUrl/users/${profile.uid}/profile
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }

  Future<void> syncPersonalTriggers({
    required String uid,
    required List<TriggerTagItem> triggers,
    String? idToken,
  }) async {
    // TODO (Rekan Tim - Backend API):
    // PUT $baseUrl/users/$uid/triggers
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }

  Future<MealReminderSettings> fetchMealReminders({
    required String uid,
  }) async {
    // TODO (Rekan Tim - Backend API):
    // GET $baseUrl/users/$uid/meal-reminders
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return MealReminderSettings.mock();
  }
}
