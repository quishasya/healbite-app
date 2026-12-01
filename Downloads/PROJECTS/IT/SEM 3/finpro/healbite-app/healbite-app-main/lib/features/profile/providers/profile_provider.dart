// lib/features/profile/providers/profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile_model.dart';
import '../services/firebase_profile_service.dart';
import '../services/healbite_api_service.dart';

class ProfileState {
  final bool isLoading;
  final bool isLoggingOut;
  final UserProfileModel profile;
  final List<ScanHistoryItem> scanHistory;
  final MealReminderSettings mealReminders;
  final String? errorMessage;

  const ProfileState({
    required this.isLoading,
    required this.isLoggingOut,
    required this.profile,
    required this.scanHistory,
    required this.mealReminders,
    this.errorMessage,
  });

  factory ProfileState.initial() {
    return ProfileState(
      isLoading: false,
      isLoggingOut: false,
      profile: UserProfileModel.mock(),
      scanHistory: ScanHistoryItem.mockList(),
      mealReminders: MealReminderSettings.mock(),
    );
  }

  int get suitableCount =>
      scanHistory.where((e) => e.status == ScanSafetyStatus.safe).length;

  int get attentionCount =>
      scanHistory.where((e) => e.status == ScanSafetyStatus.caution).length;

  int get unevaluatedCount =>
      scanHistory.where((e) => e.status == ScanSafetyStatus.avoid).length;

  ProfileState copyWith({
    bool? isLoading,
    bool? isLoggingOut,
    UserProfileModel? profile,
    List<ScanHistoryItem>? scanHistory,
    MealReminderSettings? mealReminders,
    String? errorMessage,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isLoggingOut: isLoggingOut ?? this.isLoggingOut,
      profile: profile ?? this.profile,
      scanHistory: scanHistory ?? this.scanHistory,
      mealReminders: mealReminders ?? this.mealReminders,
      errorMessage: errorMessage,
    );
  }
}

final firebaseProfileServiceProvider = Provider<ProfileRepository>((ref) {
  return FirebaseProfileService();
});

final healBiteApiServiceProvider = Provider<HealBiteApiService>((ref) {
  return const HealBiteApiService();
});

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>((ref) {
  return ProfileController(
    profileRepo: ref.watch(firebaseProfileServiceProvider),
    apiService: ref.watch(healBiteApiServiceProvider),
  );
});

class ProfileController extends StateNotifier<ProfileState> {
  final ProfileRepository _profileRepo;
  final HealBiteApiService _apiService;

  ProfileController({
    required ProfileRepository profileRepo,
    required HealBiteApiService apiService,
  })  : _profileRepo = profileRepo,
        _apiService = apiService,
        super(ProfileState.initial()) {
    loadProfileData();
  }

  Future<void> loadProfileData() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final profile = await _profileRepo.fetchUserProfile();
      final history = await _apiService.fetchScanHistory(uid: profile.uid);
      final reminders = await _apiService.fetchMealReminders(uid: profile.uid);

      final suitable =
          history.where((e) => e.status == ScanSafetyStatus.safe).length;
      final attention =
          history.where((e) => e.status == ScanSafetyStatus.caution).length;
      final unevaluated =
          history.where((e) => e.status == ScanSafetyStatus.avoid).length;

      state = state.copyWith(
        isLoading: false,
        profile: profile.copyWith(
          suitableCount: suitable,
          attentionCount: attention,
          unevaluatedCount: unevaluated,
        ),
        scanHistory: history,
        mealReminders: reminders,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal memuat data profil.',
      );
    }
  }

  /// Memperbarui Nama, Foto Profil (PFP), Pekerjaan, dan Tanggal Lahir.
  /// Umur di Profil Saya otomatis terhitung ulang dari birthDate.
  Future<void> updateProfileDetails({
    required String fullName,
    required String occupation,
    required DateTime birthDate,
    required String avatarUrl,
  }) async {
    final cleanName = fullName.trim();
    final cleanOccupation = occupation.trim();
    if (cleanName.isEmpty) return;

    final updatedProfile = state.profile.copyWith(
      fullName: cleanName,
      occupation:
          cleanOccupation.isEmpty ? state.profile.occupation : cleanOccupation,
      birthDate: birthDate,
      avatarUrl: avatarUrl,
    );

    state = state.copyWith(profile: updatedProfile);

    await _profileRepo.updateUserProfile(
      fullName: updatedProfile.fullName,
      occupation: updatedProfile.occupation,
      birthDate: updatedProfile.birthDate,
      avatarUrl: updatedProfile.avatarUrl,
    );
    await _apiService.syncUserProfile(profile: updatedProfile);
  }

  Future<void> updateStomachCondition(String condition) async {
    final trimmed = condition.trim();
    if (trimmed.isEmpty) return;

    state = state.copyWith(
      profile: state.profile.copyWith(activeCondition: trimmed),
    );
    await _profileRepo.updateStomachCondition(trimmed);
  }

  Future<void> addPersonalTrigger(String label) async {
    final clean = label.trim();
    if (clean.isEmpty) return;

    final exists = state.profile.personalTriggers.any(
      (item) => item.label.toLowerCase() == clean.toLowerCase(),
    );
    if (exists) return;

    final isCoolTone = clean.toLowerCase().contains('kopi') ||
        clean.toLowerCase().contains('teh') ||
        clean.toLowerCase().contains('soda');

    final updated = [
      ...state.profile.personalTriggers,
      TriggerTagItem(
        id: clean.toLowerCase().replaceAll(' ', '_'),
        label: clean,
        tone: isCoolTone ? TriggerTone.coolSlate : TriggerTone.warmPeach,
      ),
    ];

    state = state.copyWith(
      profile: state.profile.copyWith(personalTriggers: updated),
    );

    await _profileRepo.updatePersonalTriggers(updated);
    await _apiService.syncPersonalTriggers(
      uid: state.profile.uid,
      triggers: updated,
    );
  }

  Future<void> removePersonalTrigger(String triggerId) async {
    final updated = state.profile.personalTriggers
        .where((item) => item.id != triggerId)
        .toList();

    state = state.copyWith(
      profile: state.profile.copyWith(personalTriggers: updated),
    );

    await _profileRepo.updatePersonalTriggers(updated);
    await _apiService.syncPersonalTriggers(
      uid: state.profile.uid,
      triggers: updated,
    );
  }

  Future<void> toggleMasterMealReminder(bool enabled) async {
    final updated = state.mealReminders.copyWith(isEnabled: enabled);
    state = state.copyWith(mealReminders: updated);
    await _profileRepo.saveMealReminderSettings(updated);
  }

  Future<void> toggleMealSlot(String slotId) async {
    final updatedSlots = state.mealReminders.slots.map((slot) {
      if (slot.id != slotId) return slot;
      return slot.copyWith(isEnabled: !slot.isEnabled);
    }).toList();

    final updated = state.mealReminders.copyWith(slots: updatedSlots);
    state = state.copyWith(mealReminders: updated);
    await _profileRepo.saveMealReminderSettings(updated);
  }

  Future<void> logout() async {
    state = state.copyWith(isLoggingOut: true);
    try {
      await _profileRepo.signOut();
    } finally {
      state = state.copyWith(isLoggingOut: false);
    }
  }
}
