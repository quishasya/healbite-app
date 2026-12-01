export interface FlutterFileEntry {
  path: string;
  label: string;
  layer: 'models' | 'services' | 'providers' | 'widgets' | 'screens' | 'navigation';
  description: string;
  code: string;
}

export const FLUTTER_FILES: FlutterFileEntry[] = [
  {
    path: 'lib/features/profile/models/user_profile_model.dart',
    label: 'user_profile_model.dart',
    layer: 'models',
    description:
        'Immutable Dart models with dynamic age computed from birthDate, ScanHistoryItem, and MealReminderSettings.',
    code: `// lib/features/profile/models/user_profile_model.dart
// Model data untuk Profil Pengguna (termasuk hitung umur otomatis dari birthDate),
// Riwayat Scan, dan Pengingat Jam Makan HealBite.

enum ScanSafetyStatus {
  safe,
  caution,
  avoid;

  String get label {
    switch (this) {
      case ScanSafetyStatus.safe:
        return 'Aman';
      case ScanSafetyStatus.caution:
        return 'Perlu Diperhatikan';
      case ScanSafetyStatus.avoid:
        return 'Hindari';
    }
  }

  static ScanSafetyStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'avoid':
      case 'hindari':
        return ScanSafetyStatus.avoid;
      case 'caution':
      case 'warning':
      case 'perlu diperhatikan':
        return ScanSafetyStatus.caution;
      case 'safe':
      case 'aman':
      default:
        return ScanSafetyStatus.safe;
    }
  }
}

enum TriggerTone {
  coolSlate,
  warmPeach,
}

class TriggerTagItem {
  final String id;
  final String label;
  final TriggerTone tone;

  const TriggerTagItem({
    required this.id,
    required this.label,
    this.tone = TriggerTone.warmPeach,
  });

  factory TriggerTagItem.fromJson(Map<String, dynamic> json) {
    return TriggerTagItem(
      id: (json['id'] ?? json['label'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      tone: json['tone'] == 'coolSlate'
          ? TriggerTone.coolSlate
          : TriggerTone.warmPeach,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'tone': tone == TriggerTone.coolSlate ? 'coolSlate' : 'warmPeach',
    };
  }
}

class UserProfileModel {
  final String uid;
  final String fullName;
  final String occupation;
  final DateTime birthDate;
  final String avatarUrl;
  final String activeCondition; // Contoh: "Maag / Gastritis"
  final int weeklyScanCount;
  final int riskyScanCount;
  final List<TriggerTagItem> personalTriggers;

  const UserProfileModel({
    required this.uid,
    required this.fullName,
    required this.occupation,
    required this.birthDate,
    required this.avatarUrl,
    required this.activeCondition,
    required this.weeklyScanCount,
    required this.riskyScanCount,
    required this.personalTriggers,
  });

  /// Menghitung umur secara akurat berdasarkan tanggal lahir terhadap tanggal hari ini.
  int get age => calculateAge(birthDate);

  static int calculateAge(DateTime birthDate, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    int years = now.year - birthDate.year;
    final hasNotHadBirthdayYet =
        now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day);
    if (hasNotHadBirthdayYet) {
      years--;
    }
    return years < 0 ? 0 : years;
  }

  String get subtitleInfo => '$occupation \u2022 $age tahun';

  UserProfileModel copyWith({
    String? uid,
    String? fullName,
    String? occupation,
    DateTime? birthDate,
    String? avatarUrl,
    String? activeCondition,
    int? weeklyScanCount,
    int? riskyScanCount,
    List<TriggerTagItem>? personalTriggers,
  }) {
    return UserProfileModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      occupation: occupation ?? this.occupation,
      birthDate: birthDate ?? this.birthDate,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      activeCondition: activeCondition ?? this.activeCondition,
      weeklyScanCount: weeklyScanCount ?? this.weeklyScanCount,
      riskyScanCount: riskyScanCount ?? this.riskyScanCount,
      personalTriggers: personalTriggers ?? this.personalTriggers,
    );
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final rawTriggers = json['personalTriggers'] as List<dynamic>? ?? [];
    final parsedBirthDate = DateTime.tryParse(
          (json['birthDate'] ?? '').toString(),
        ) ??
        DateTime(2007, 5, 14);

    return UserProfileModel(
      uid: (json['uid'] ?? '').toString(),
      fullName: (json['fullName'] ?? 'Anika Putri').toString(),
      occupation: (json['occupation'] ?? 'Pelajar').toString(),
      birthDate: parsedBirthDate,
      avatarUrl: (json['avatarUrl'] ?? '').toString(),
      activeCondition:
          (json['activeCondition'] ?? 'Maag / Gastritis').toString(),
      weeklyScanCount: (json['weeklyScanCount'] as num?)?.toInt() ?? 0,
      riskyScanCount: (json['riskyScanCount'] as num?)?.toInt() ?? 0,
      personalTriggers: rawTriggers.map((item) {
        if (item is Map<String, dynamic>) {
          return TriggerTagItem.fromJson(item);
        }
        final label = item.toString();
        final isCoffee = label.toLowerCase().contains('kopi');
        return TriggerTagItem(
          id: label.toLowerCase().replaceAll(' ', '_'),
          label: label,
          tone: isCoffee ? TriggerTone.coolSlate : TriggerTone.warmPeach,
        );
      }).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'fullName': fullName,
      'occupation': occupation,
      'birthDate': birthDate.toIso8601String(),
      'age': age,
      'avatarUrl': avatarUrl,
      'activeCondition': activeCondition,
      'weeklyScanCount': weeklyScanCount,
      'riskyScanCount': riskyScanCount,
      'personalTriggers': personalTriggers.map((e) => e.toJson()).toList(),
    };
  }

  /// Data mock default agar preview UI langsung tampil rapi.
  factory UserProfileModel.mock() {
    return UserProfileModel(
      uid: 'preview-uid-anika',
      fullName: 'Anika Putri',
      occupation: 'Pelajar',
      birthDate: DateTime(2007, 5, 14),
      avatarUrl: 'assets/images/avatar_anika.png',
      activeCondition: 'Maag / Gastritis',
      weeklyScanCount: 20,
      riskyScanCount: 3,
      personalTriggers: const [
        TriggerTagItem(
          id: 'kopi_susu',
          label: 'Kopi Susu',
          tone: TriggerTone.coolSlate,
        ),
        TriggerTagItem(
          id: 'gorengan',
          label: 'Gorengan',
          tone: TriggerTone.warmPeach,
        ),
        TriggerTagItem(
          id: 'pedas',
          label: 'Pedas',
          tone: TriggerTone.warmPeach,
        ),
      ],
    );
  }
}

class ScanHistoryItem {
  final String id;
  final String foodName;
  final String category;
  final DateTime scannedAt;
  final ScanSafetyStatus status;
  final List<String> matchedTriggers;
  final int calories;

  const ScanHistoryItem({
    required this.id,
    required this.foodName,
    required this.category,
    required this.scannedAt,
    required this.status,
    required this.matchedTriggers,
    required this.calories,
  });

  factory ScanHistoryItem.fromJson(Map<String, dynamic> json) {
    return ScanHistoryItem(
      id: (json['id'] ?? '').toString(),
      foodName: (json['foodName'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      scannedAt: DateTime.tryParse((json['scannedAt'] ?? '').toString()) ??
          DateTime.now(),
      status: ScanSafetyStatus.fromString(json['status']?.toString()),
      matchedTriggers: (json['matchedTriggers'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      calories: (json['calories'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodName': foodName,
      'category': category,
      'scannedAt': scannedAt.toIso8601String(),
      'status': status.name,
      'matchedTriggers': matchedTriggers,
      'calories': calories,
    };
  }

  static List<ScanHistoryItem> mockList() {
    final now = DateTime.now();
    return [
      ScanHistoryItem(
        id: 'scan_01',
        foodName: 'Es Kopi Susu Gula Aren',
        category: 'Minuman Kafein',
        scannedAt: now.subtract(const Duration(hours: 2)),
        status: ScanSafetyStatus.caution,
        matchedTriggers: const ['Kopi Susu'],
        calories: 180,
      ),
      ScanHistoryItem(
        id: 'scan_02',
        foodName: 'Ayam Geprek Sambal Korek',
        category: 'Makanan Pedas & Goreng',
        scannedAt: now.subtract(const Duration(days: 1, hours: 3)),
        status: ScanSafetyStatus.avoid,
        matchedTriggers: const ['Pedas', 'Gorengan'],
        calories: 450,
      ),
      ScanHistoryItem(
        id: 'scan_03',
        foodName: 'Biskuit Gandum Oat',
        category: 'Camilan Ramah Lambung',
        scannedAt: now.subtract(const Duration(days: 1, hours: 8)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 130,
      ),
      ScanHistoryItem(
        id: 'scan_04',
        foodName: 'Bakwan Jagung Goreng',
        category: 'Gorengan',
        scannedAt: now.subtract(const Duration(days: 2)),
        status: ScanSafetyStatus.caution,
        matchedTriggers: const ['Gorengan'],
        calories: 210,
      ),
      ScanHistoryItem(
        id: 'scan_05',
        foodName: 'Bubur Ayam Polos (Tanpa Sambal)',
        category: 'Sarapan Lembut',
        scannedAt: now.subtract(const Duration(days: 3)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 260,
      ),
    ];
  }
}

class MealSlotReminder {
  final String id;
  final String periodLabel; // Pagi, Siang, Malam
  final String timeText; // 07:00, 12:30, 18:30
  final bool isEnabled;

  const MealSlotReminder({
    required this.id,
    required this.periodLabel,
    required this.timeText,
    this.isEnabled = true,
  });

  MealSlotReminder copyWith({
    String? id,
    String? periodLabel,
    String? timeText,
    bool? isEnabled,
  }) {
    return MealSlotReminder(
      id: id ?? this.id,
      periodLabel: periodLabel ?? this.periodLabel,
      timeText: timeText ?? this.timeText,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  factory MealSlotReminder.fromJson(Map<String, dynamic> json) {
    return MealSlotReminder(
      id: (json['id'] ?? '').toString(),
      periodLabel: (json['periodLabel'] ?? '').toString(),
      timeText: (json['timeText'] ?? '07:00').toString(),
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'periodLabel': periodLabel,
      'timeText': timeText,
      'isEnabled': isEnabled,
    };
  }
}

class MealReminderSettings {
  final bool isEnabled;
  final List<MealSlotReminder> slots;

  const MealReminderSettings({
    required this.isEnabled,
    required this.slots,
  });

  MealReminderSettings copyWith({
    bool? isEnabled,
    List<MealSlotReminder>? slots,
  }) {
    return MealReminderSettings(
      isEnabled: isEnabled ?? this.isEnabled,
      slots: slots ?? this.slots,
    );
  }

  factory MealReminderSettings.fromJson(Map<String, dynamic> json) {
    final rawSlots = json['slots'] as List<dynamic>? ?? [];
    return MealReminderSettings(
      isEnabled: json['isEnabled'] as bool? ?? true,
      slots: rawSlots
          .whereType<Map<String, dynamic>>()
          .map(MealSlotReminder.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isEnabled': isEnabled,
      'slots': slots.map((e) => e.toJson()).toList(),
    };
  }

  factory MealReminderSettings.mock() {
    return const MealReminderSettings(
      isEnabled: true,
      slots: [
        MealSlotReminder(id: 'pagi', periodLabel: 'Pagi', timeText: '07:00'),
        MealSlotReminder(id: 'siang', periodLabel: 'Siang', timeText: '12:30'),
        MealSlotReminder(id: 'malam', periodLabel: 'Malam', timeText: '18:30'),
      ],
    );
  }
}
`,
  },
  {
    path: 'lib/features/profile/services/firebase_profile_service.dart',
    label: 'firebase_profile_service.dart',
    layer: 'services',
    description:
        'Repository interface + Firebase Auth/Firestore stub with updateUserProfile (name, avatar/pfp, birthDate -> age) and safe Firebase.apps guard.',
    code: `// lib/features/profile/services/firebase_profile_service.dart
// Stub layanan Firebase Auth & Cloud Firestore untuk fitur Profil Saya.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_profile_model.dart';

abstract class ProfileRepository {
  Future<UserProfileModel> fetchUserProfile();
  Future<void> updateUserProfile({
    required String fullName,
    required String occupation,
    required DateTime birthDate,
    required String avatarUrl,
  });
  Future<void> updateStomachCondition(String newCondition);
  Future<void> updatePersonalTriggers(List<TriggerTagItem> triggers);
  Future<void> saveMealReminderSettings(MealReminderSettings settings);
  Future<void> signOut();
}

class FirebaseProfileService implements ProfileRepository {
  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  @override
  Future<UserProfileModel> fetchUserProfile() async {
    if (!_isFirebaseReady) {
      return UserProfileModel.mock();
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return UserProfileModel.mock();

      // TODO (Rekan Tim - Firebase): Sesuaikan nama field dengan dokumen hasil onboarding
      // di koleksi 'users/{uid}'.
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists || doc.data() == null) {
        return UserProfileModel.mock().copyWith(
          uid: user.uid,
          fullName: user.displayName ?? 'Anika Putri',
        );
      }

      return UserProfileModel.fromJson({
        'uid': user.uid,
        ...doc.data()!,
      });
    } catch (_) {
      return UserProfileModel.mock();
    }
  }

  @override
  Future<void> updateUserProfile({
    required String fullName,
    required String occupation,
    required DateTime birthDate,
    required String avatarUrl,
  }) async {
    if (!_isFirebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // TODO (Rekan Tim - Firebase Storage & Auth):
    // 1. Jika avatarUrl berupa path file lokal (dari image_picker), upload ke
    //    FirebaseStorage.instance.ref('avatars/\${user.uid}.jpg') lalu ambil downloadURL.
    // 2. Sinkronkan displayName ke FirebaseAuth.instance.currentUser?.updateDisplayName(fullName).
    await user.updateDisplayName(fullName);

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fullName': fullName,
      'occupation': occupation,
      'birthDate': birthDate.toIso8601String(),
      'age': UserProfileModel.calculateAge(birthDate),
      'avatarUrl': avatarUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updateStomachCondition(String newCondition) async {
    if (!_isFirebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'activeCondition': newCondition,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updatePersonalTriggers(List<TriggerTagItem> triggers) async {
    if (!_isFirebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'personalTriggers': triggers.map((t) => t.toJson()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> saveMealReminderSettings(MealReminderSettings settings) async {
    if (!_isFirebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'mealReminderSettings': settings.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> signOut() async {
    if (!_isFirebaseReady) return;
    await FirebaseAuth.instance.signOut();
  }
}
`,
  },
  {
    path: 'lib/features/profile/services/healbite_api_service.dart',
    label: 'healbite_api_service.dart',
    layer: 'services',
    description:
        'REST API client stub for weekly scan analytics, full scan history, profile sync, and meal reminder endpoints.',
    code: `// lib/features/profile/services/healbite_api_service.dart
// Stub REST API Client untuk integrasi backend HealBite.

import '../models/user_profile_model.dart';

class WeeklyScanSummary {
  final int totalScannedThisWeek;
  final int attentionRequiredCount;

  const WeeklyScanSummary({
    required this.totalScannedThisWeek,
    required this.attentionRequiredCount,
  });
}

class HealBiteApiService {
  final String baseUrl;

  const HealBiteApiService({
    this.baseUrl = 'https://api.healbite.id/v1',
  });

  Future<WeeklyScanSummary> fetchWeeklyScanSummary({
    required String uid,
    String? idToken,
  }) async {
    // TODO (Rekan Tim - Backend API):
    // GET $baseUrl/users/$uid/scan-summary?range=7d
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return const WeeklyScanSummary(
      totalScannedThisWeek: 20,
      attentionRequiredCount: 3,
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
    // PUT $baseUrl/users/\${profile.uid}/profile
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
`,
  },
  {
    path: 'lib/features/profile/providers/profile_provider.dart',
    label: 'profile_provider.dart',
    layer: 'providers',
    description:
        'Riverpod StateNotifierProvider managing ProfileScreen state, including updateProfileDetails (name, pfp, birthDate -> auto age).',
    code: `// lib/features/profile/providers/profile_provider.dart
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
      final summary = await _apiService.fetchWeeklyScanSummary(uid: profile.uid);
      final history = await _apiService.fetchScanHistory(uid: profile.uid);
      final reminders = await _apiService.fetchMealReminders(uid: profile.uid);

      state = state.copyWith(
        isLoading: false,
        profile: profile.copyWith(
          weeklyScanCount: summary.totalScannedThisWeek,
          riskyScanCount: summary.attentionRequiredCount,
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
      occupation: cleanOccupation.isEmpty ? state.profile.occupation : cleanOccupation,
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
`,
  },
  {
    path: 'lib/features/profile/widgets/profile_header_section.dart',
    label: 'profile_header_section.dart',
    layer: 'widgets',
    description:
        'Header with centered "Profil Saya", editable avatar + camera badge, name + edit button, dynamic age subtitle from birthDate, and active stomach condition pill.',
    code: `// lib/features/profile/widgets/profile_header_section.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';

class ProfileHeaderSection extends StatelessWidget {
  final UserProfileModel profile;
  final VoidCallback onTapEditProfile;
  final VoidCallback? onTapConditionBadge;

  const ProfileHeaderSection({
    super.key,
    required this.profile,
    required this.onTapEditProfile,
    this.onTapConditionBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Profil Saya',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _EditableAvatar(
              avatarUrl: profile.avatarUrl,
              name: profile.fullName,
              onTap: onTapEditProfile,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          profile.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: onTapEditProfile,
                        borderRadius: BorderRadius.circular(999),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 17,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    profile.subtitleInfo,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: onTapConditionBadge,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: const Color(0xFF8EC5FF),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Profil Aktif: \${profile.activeCondition}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EditableAvatar extends StatelessWidget {
  final String avatarUrl;
  final String name;
  final VoidCallback onTap;

  const _EditableAvatar({
    required this.avatarUrl,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE0ECFF),
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E3A8A).withValues(alpha:(0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: _buildImage(),
            ),
          ),
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFF0066FF),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (avatarUrl.startsWith('http')) {
      return Image.network(
        avatarUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _FallbackInitials(name: name),
      );
    }
    if (avatarUrl.startsWith('assets/')) {
      return Image.asset(
        avatarUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _FallbackInitials(name: name),
      );
    }
    if (avatarUrl.isNotEmpty && !avatarUrl.startsWith('preset:')) {
      return Image.file(
        File(avatarUrl),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _FallbackInitials(name: name),
      );
    }
    return _FallbackInitials(name: name, presetKey: avatarUrl);
  }
}

class _FallbackInitials extends StatelessWidget {
  final String name;
  final String presetKey;

  const _FallbackInitials({
    required this.name,
    this.presetKey = '',
  });

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\\s+'))
        .take(2)
        .map((part) => part.isNotEmpty ? part[0].toUpperCase() : '')
        .join();

    Color bg = const Color(0xFFDBEAFE);
    Color fg = const Color(0xFF1D4ED8);
    if (presetKey == 'preset:peach') {
      bg = const Color(0xFFFFEDD5);
      fg = const Color(0xFFC2410C);
    } else if (presetKey == 'preset:mint') {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF15803D);
    }

    return Container(
      color: bg,
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? 'HB' : initials,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
`,
  },
  {
    path: 'lib/features/profile/widgets/profile_stat_cards.dart',
    label: 'profile_stat_cards.dart',
    layer: 'widgets',
    description:
        'Side-by-side stat cards with subtle blue borders: weekly scanned food count (blue) and attention-needed food count (orange).',
    code: `// lib/features/profile/widgets/profile_stat_cards.dart
import 'package:flutter/material.dart';

class ProfileStatCards extends StatelessWidget {
  final int weeklyScanCount;
  final int riskyScanCount;
  final VoidCallback? onTapWeeklyCard;
  final VoidCallback? onTapRiskyCard;

  const ProfileStatCards({
    super.key,
    required this.weeklyScanCount,
    required this.riskyScanCount,
    this.onTapWeeklyCard,
    this.onTapRiskyCard,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatCard(
              value: weeklyScanCount.toString(),
              valueColor: const Color(0xFF0066FF),
              caption: 'Makanan di-scan minggu ini',
              onTap: onTapWeeklyCard,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              value: riskyScanCount.toString(),
              valueColor: const Color(0xFFF97316),
              caption: 'Perlu diperhatikan',
              onTap: onTapRiskyCard,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final Color valueColor;
  final String caption;
  final VoidCallback? onTap;

  const _StatCard({
    required this.value,
    required this.valueColor,
    required this.caption,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF93C5FD),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3B82F6).withValues(alpha:(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                caption,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
`,
  },
  {
    path: 'lib/features/profile/widgets/stomach_health_card.dart',
    label: 'stomach_health_card.dart',
    layer: 'widgets',
    description:
        'Stomach health profile card ("Profil Kesehatan Lambung") with "Ubah" link, removable trigger chips, and "+ Tambah" pill button.',
    code: `// lib/features/profile/widgets/stomach_health_card.dart
import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';

class StomachHealthCard extends StatelessWidget {
  final List<TriggerTagItem> triggers;
  final VoidCallback onTapEditCondition;
  final ValueChanged<String> onRemoveTrigger;
  final VoidCallback onTapAddTrigger;

  const StomachHealthCard({
    super.key,
    required this.triggers,
    required this.onTapEditCondition,
    required this.onRemoveTrigger,
    required this.onTapAddTrigger,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF93C5FD),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withValues(alpha:(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Profil Kesehatan Lambung',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              TextButton(
                onPressed: onTapEditCondition,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0066FF),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  minimumSize: const Size(44, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Ubah',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Pemicu Pribadi',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...triggers.map(
                (trigger) => _TriggerChip(
                  item: trigger,
                  onRemove: () => onRemoveTrigger(trigger.id),
                ),
              ),
              _AddTriggerButton(onTap: onTapAddTrigger),
            ],
          ),
        ],
      ),
    );
  }
}

class _TriggerChip extends StatelessWidget {
  final TriggerTagItem item;
  final VoidCallback onRemove;

  const _TriggerChip({
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCool = item.tone == TriggerTone.coolSlate;
    final Color bgColor =
        isCool ? const Color(0xFFE5EDF8) : const Color(0xFFFCE8D5);
    final Color textColor =
        isCool ? const Color(0xFF334155) : const Color(0xFF475569);

    return Container(
      padding: const EdgeInsets.only(left: 14, right: 8, top: 7, bottom: 7),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: textColor.withValues(alpha:(0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTriggerButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddTriggerButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: const Color(0xFF3B82F6),
              width: 1.2,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_rounded,
                size: 17,
                color: Color(0xFF0066FF),
              ),
              SizedBox(width: 4),
              Text(
                'Tambah',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0066FF),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
`,
  },
  {
    path: 'lib/features/profile/widgets/heal_bite_extra_sections.dart',
    label: 'heal_bite_extra_sections.dart',
    layer: 'widgets',
    description:
        'Compact single-card menu rows for Riwayat Scan Lengkap, Pengingat Jam Makan, and Referensi & Disclaimer Medis, plus Edit Profil (Name, PFP, Birthdate -> Age) and feature pop-up sheets.',
    code: `// lib/features/profile/widgets/heal_bite_extra_sections.dart
import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';

/// Menu ringkas 3 baris agar halaman Profil Saya tetap rapi & proporsional.
/// Masing-masing baris membuka modal bottom sheet pop-up.
class ProfileCompactMenuCard extends StatelessWidget {
  final int historyCount;
  final MealReminderSettings mealReminders;
  final VoidCallback onTapScanHistory;
  final VoidCallback onTapMealReminders;
  final VoidCallback onTapMedicalReference;

  const ProfileCompactMenuCard({
    super.key,
    required this.historyCount,
    required this.mealReminders,
    required this.onTapScanHistory,
    required this.onTapMealReminders,
    required this.onTapMedicalReference,
  });

  @override
  Widget build(BuildContext context) {
    final activeSlotCount =
        mealReminders.slots.where((slot) => slot.isEnabled).length;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _CompactMenuRow(
            icon: Icons.history_rounded,
            iconBg: const Color(0xFFEBF3FF),
            iconColor: const Color(0xFF0066FF),
            title: 'Riwayat Scan Lengkap',
            trailingText: '$historyCount item',
            onTap: onTapScanHistory,
          ),
          const Divider(height: 1, indent: 56, color: Color(0xFFF3F4F6)),
          _CompactMenuRow(
            icon: Icons.alarm_rounded,
            iconBg: const Color(0xFFEBF3FF),
            iconColor: const Color(0xFF0066FF),
            title: 'Pengingat Jam Makan',
            trailingText: mealReminders.isEnabled
                ? 'Aktif ($activeSlotCount jadwal)'
                : 'Nonaktif',
            trailingHighlight: mealReminders.isEnabled,
            onTap: onTapMealReminders,
          ),
          const Divider(height: 1, indent: 56, color: Color(0xFFF3F4F6)),
          _CompactMenuRow(
            icon: Icons.medical_information_outlined,
            iconBg: const Color(0xFFF3F4F6),
            iconColor: const Color(0xFF374151),
            title: 'Referensi & Disclaimer Medis',
            onTap: onTapMedicalReference,
          ),
        ],
      ),
    );
  }
}

class _CompactMenuRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? trailingText;
  final bool trailingHighlight;
  final VoidCallback onTap;

  const _CompactMenuRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.trailingText,
    this.trailingHighlight = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: trailingHighlight
                      ? const Color(0xFF0066FF)
                      : const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(width: 4),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF9CA3AF),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal Bottom Sheet untuk Edit Profil (Nama, Foto Profil/PFP, Pekerjaan, & Tanggal Lahir -> Umur)
Future<void> showEditProfileSheet({
  required BuildContext context,
  required UserProfileModel profile,
  required Future<void> Function({
    required String fullName,
    required String occupation,
    required DateTime birthDate,
    required String avatarUrl,
  }) onSave,
}) async {
  final nameController = TextEditingController(text: profile.fullName);
  final occupationController = TextEditingController(text: profile.occupation);
  DateTime selectedBirthDate = profile.birthDate;
  String selectedAvatar = profile.avatarUrl;

  const avatarChoices = [
    (key: 'assets/images/avatar_anika.png', label: 'Default'),
    (key: 'preset:blue', label: 'Biru'),
    (key: 'preset:peach', label: 'Peach'),
    (key: 'preset:mint', label: 'Mint'),
  ];

  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '\${date.day} \${months[date.month - 1]} \${date.year}';
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final calculatedAge = UserProfileModel.calculateAge(selectedBirthDate);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Edit Profil Saya',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Pilihan Foto Profil (PFP)
                  const Text(
                    'Foto Profil',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ...avatarChoices.map((choice) {
                        final isSelected = selectedAvatar == choice.key;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: InkWell(
                            onTap: () =>
                                setModalState(() => selectedAvatar = choice.key),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: choice.key == 'preset:peach'
                                    ? const Color(0xFFFFEDD5)
                                    : choice.key == 'preset:mint'
                                        ? const Color(0xFFDCFCE7)
                                        : const Color(0xFFDBEAFE),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF0066FF)
                                      : const Color(0xFFE5E7EB),
                                  width: isSelected ? 2.5 : 1,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                choice.label[0],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E3A8A),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      OutlinedButton.icon(
                        onPressed: () {
                          // TODO (Rekan Tim - image_picker):
                          // final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                          // if (picked != null) setModalState(() => selectedAvatar = picked.path);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(Icons.photo_library_outlined, size: 16),
                        label: const Text(
                          'Galeri',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Nama Lengkap
                  const Text(
                    'Nama Lengkap',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan nama lengkap',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Pekerjaan / Status
                  const Text(
                    'Status / Pekerjaan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: occupationController,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Pelajar, Mahasiswa, Karyawan',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tanggal Lahir -> Hitung Umur Otomatis
                  const Text(
                    'Tanggal Lahir',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedBirthDate,
                        firstDate: DateTime(1940),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setModalState(() => selectedBirthDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cake_outlined,
                            size: 18,
                            color: Color(0xFF0066FF),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              formatDate(selectedBirthDate),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF3FF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Umur: $calculatedAge tahun',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0066FF),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await onSave(
                          fullName: nameController.text,
                          occupation: occupationController.text,
                          birthDate: selectedBirthDate,
                          avatarUrl: selectedAvatar,
                        );
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('Simpan Profil'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Modal Bottom Sheet (Pop-up) untuk Pengingat Jam Makan
void showMealReminderSheet({
  required BuildContext context,
  required MealReminderSettings initialSettings,
  required ValueChanged<bool> onToggleMaster,
  required ValueChanged<String> onToggleSlot,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      MealReminderSettings localSettings = initialSettings;

      return StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pengingat Jam Makan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Jaga lambung tetap terisi tepat waktu',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: localSettings.isEnabled,
                      activeColor: Colors.white,
                      activeTrackColor: const Color(0xFF0066FF),
                      onChanged: (val) {
                        setModalState(() {
                          localSettings = localSettings.copyWith(isEnabled: val);
                        });
                        onToggleMaster(val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: localSettings.slots.map((slot) {
                    final active = localSettings.isEnabled && slot.isEnabled;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: slot == localSettings.slots.last ? 0 : 8,
                        ),
                        child: InkWell(
                          onTap: localSettings.isEnabled
                              ? () {
                                  setModalState(() {
                                    localSettings = localSettings.copyWith(
                                      slots: localSettings.slots.map((s) {
                                        if (s.id != slot.id) return s;
                                        return s.copyWith(
                                          isEnabled: !s.isEnabled,
                                        );
                                      }).toList(),
                                    );
                                  });
                                  onToggleSlot(slot.id);
                                }
                              : null,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFFEFF6FF)
                                  : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active
                                    ? const Color(0xFFBFDBFE)
                                    : const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  slot.periodLabel,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: active
                                        ? const Color(0xFF1D4ED8)
                                        : const Color(0xFF6B7280),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  slot.timeText,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? const Color(0xFF111827)
                                        : const Color(0xFF9CA3AF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Selesai'),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _StatusBadge extends StatelessWidget {
  final ScanSafetyStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    late Color bgColor;
    late Color textColor;

    switch (status) {
      case ScanSafetyStatus.safe:
        bgColor = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF15803D);
        break;
      case ScanSafetyStatus.caution:
        bgColor = const Color(0xFFFFEDD5);
        textColor = const Color(0xFFC2410C);
        break;
      case ScanSafetyStatus.avoid:
        bgColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFB91C1C);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

/// Modal Bottom Sheet untuk Riwayat Scan Lengkap
void showFullScanHistorySheet(
  BuildContext context,
  List<ScanHistoryItem> items,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Riwayat Scan Lengkap',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.foodName,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.matchedTriggers.isEmpty
                                      ? '\${item.category} \u2022 \${item.calories} kkal'
                                      : 'Pemicu: \${item.matchedTriggers.join(", ")} \u2022 \${item.calories} kkal',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          _StatusBadge(status: item.status),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Modal Bottom Sheet untuk Referensi & Disclaimer Medis
void showMedicalReferenceSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Referensi & Disclaimer Medis',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '1. Panduan Nutrisi Gastritis & GERD (Kemenkes RI & ACG Guidelines): '
              'membatasi makanan tinggi lemak jenuh, cabai/pedas berlebih, kafein, '
              'serta menjaga jadwal makan teratur.',
              style: TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFF374151)),
            ),
            const SizedBox(height: 10),
            const Text(
              '2. Disclaimer Medis: Toleransi makanan setiap individu berbeda. '
              'HealBite adalah pendamping edukatif dan bukan pengganti diagnosis dokter.',
              style: TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFF374151)),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Saya Mengerti'),
              ),
            ),
          ],
        ),
      );
    },
  );
}
`,
  },
  {
    path: 'lib/features/profile/screens/profile_screen.dart',
    label: 'profile_screen.dart',
    layer: 'screens',
    description:
        'Clean, balanced "Profil Saya" screen with Edit Profil (Name, PFP, Birthdate -> Age), Stat Cards, Stomach Health Card, compact 3-row pop-up menu, and Logout.',
    code: `// lib/features/profile/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile_model.dart';
import '../providers/profile_provider.dart';
import '../widgets/heal_bite_extra_sections.dart';
import '../widgets/profile_header_section.dart';
import '../widgets/profile_stat_cards.dart';
import '../widgets/stomach_health_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileControllerProvider);
    final controller = ref.read(profileControllerProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.28, 0.55],
            colors: [
              Color(0xFFD5E7FF),
              Color(0xFFF3F8FF),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: controller.loadProfileData,
            color: const Color(0xFF0066FF),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 128),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ProfileHeaderSection(
                        profile: state.profile,
                        onTapEditProfile: () => showEditProfileSheet(
                          context: context,
                          profile: state.profile,
                          onSave: controller.updateProfileDetails,
                        ),
                        onTapConditionBadge: () => _showEditConditionSheet(
                          context,
                          state.profile.activeCondition,
                          controller.updateStomachCondition,
                        ),
                      ),
                      const SizedBox(height: 22),
                      ProfileStatCards(
                        weeklyScanCount: state.profile.weeklyScanCount,
                        riskyScanCount: state.profile.riskyScanCount,
                        onTapWeeklyCard: () => showFullScanHistorySheet(
                          context,
                          state.scanHistory,
                        ),
                        onTapRiskyCard: () {
                          final riskyOnly = state.scanHistory
                              .where((e) => e.status != ScanSafetyStatus.safe)
                              .toList();
                          showFullScanHistorySheet(
                            context,
                            riskyOnly.isEmpty ? state.scanHistory : riskyOnly,
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      StomachHealthCard(
                        triggers: state.profile.personalTriggers,
                        onTapEditCondition: () => _showEditConditionSheet(
                          context,
                          state.profile.activeCondition,
                          controller.updateStomachCondition,
                        ),
                        onRemoveTrigger: controller.removePersonalTrigger,
                        onTapAddTrigger: () => _showAddTriggerDialog(
                          context,
                          controller.addPersonalTrigger,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Menu ringkas (pop-up modal untuk Riwayat Scan, Pengingat Makan, & Referensi Medis)
                      ProfileCompactMenuCard(
                        historyCount: state.scanHistory.length,
                        mealReminders: state.mealReminders,
                        onTapScanHistory: () => showFullScanHistorySheet(
                          context,
                          state.scanHistory,
                        ),
                        onTapMealReminders: () => showMealReminderSheet(
                          context: context,
                          initialSettings: state.mealReminders,
                          onToggleMaster: controller.toggleMasterMealReminder,
                          onToggleSlot: controller.toggleMealSlot,
                        ),
                        onTapMedicalReference: () =>
                            showMedicalReferenceSheet(context),
                      ),
                      const SizedBox(height: 22),
                      _LogoutButton(
                        isLoading: state.isLoggingOut,
                        onPressed: () => _confirmLogout(
                          context,
                          controller.logout,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showEditConditionSheet(
    BuildContext context,
    String currentCondition,
    Future<void> Function(String) onSave,
  ) async {
    const options = [
      'Maag / Gastritis',
      'GERD',
      'Dispepsia',
      'Sensitif Pedas & Kafein',
    ];
    String selected = currentCondition;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Ubah Kondisi Lambung Aktif',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Profil ini digunakan untuk menyesuaikan peringatan scan makanan.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...options.map(
                    (option) => RadioListTile<String>(
                      value: option,
                      groupValue: selected,
                      activeColor: const Color(0xFF0066FF),
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        option,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() => selected = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        onSave(selected);
                        Navigator.pop(context);
                      },
                      child: const Text('Simpan Perubahan'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showAddTriggerDialog(
    BuildContext context,
    Future<void> Function(String) onAdd,
  ) async {
    final textController = TextEditingController();
    const quickSuggestions = [
      'Santan',
      'Asam',
      'Minuman Soda',
      'Mie Instan',
      'Cokelat',
    ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tambah Pemicu Pribadi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                autofocus: true,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Seblak, Teh Manis, Cokelat...',
                ),
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty) {
                    onAdd(val.trim());
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Saran cepat:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: quickSuggestions.map((item) {
                  return ActionChip(
                    label: Text(item),
                    backgroundColor: const Color(0xFFF3F4F6),
                    side: BorderSide.none,
                    onPressed: () {
                      onAdd(item);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final value = textController.text.trim();
                    if (value.isNotEmpty) {
                      onAdd(value);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Tambahkan'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    Future<void> Function() onLogout,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari HealBite?'),
        content: const Text(
          'Anda perlu masuk kembali untuk mengakses riwayat scan dan profil lambung Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await onLogout();
    }
  }
}

class _LogoutButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const _LogoutButton({
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : const Text(
                'Logout',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
`,
  },
  {
    path: 'lib/core/widgets/main_nav_shell.dart',
    label: 'main_nav_shell.dart',
    layer: 'navigation',
    description:
        'Floating pill bottom navigation bar matching the attached reference: Beranda, prominent center blue Scan button, and active Profil pill.',
    code: `// lib/core/widgets/main_nav_shell.dart
import 'package:flutter/material.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/scanner/screens/scanner_screen.dart';

class MainNavShell extends StatefulWidget {
  final int initialIndex;

  const MainNavShell({
    super.key,
    this.initialIndex = 2,
  });

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final List<Widget> _pages = const [
    HomeScreen(),
    ScannerScreen(),
    ProfileScreen(),
  ];

  void _onSelectTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Container(
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(38),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha:(0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavItemButton(
                icon: Icons.home_rounded,
                label: 'Beranda',
                isSelected: _currentIndex == 0,
                onTap: () => _onSelectTab(0),
              ),
              _CenterScanButton(
                isActive: _currentIndex == 1,
                onTap: () => _onSelectTab(1),
              ),
              _NavItemButton(
                icon: Icons.person_rounded,
                label: 'Profil',
                isSelected: _currentIndex == 2,
                onTap: () => _onSelectTab(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItemButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItemButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFFDBEAFE) : Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 72,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 24,
                color: isSelected
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF1F2937),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF1D4ED8)
                      : const Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterScanButton extends StatelessWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _CenterScanButton({
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? const Color(0xFF0052CC) : const Color(0xFF0066FF),
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: const Color(0xFF0066FF).withValues(alpha:(0.35),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 52,
          height: 52,
          child: Icon(
            Icons.qr_code_scanner_rounded,
            color: Colors.white,
            size: 26,
          ),
        ),
      ),
    );
  }
}
`,
  },
];
