// lib/features/profile/models/user_profile_model.dart
// Model data untuk Profil Pengguna (termasuk hitung umur otomatis dari birthDate),
// statistik evaluasi makanan, Riwayat Scan, dan Pengingat Jam Makan HealBite.

enum ScanSafetyStatus {
  safe,
  caution,
  avoid;

  String get label {
    switch (this) {
      case ScanSafetyStatus.safe:
        return 'Berpotensi Cocok';
      case ScanSafetyStatus.caution:
        return 'Perlu Diperhatikan';
      case ScanSafetyStatus.avoid:
        return 'Belum Dievaluasi';
    }
  }

  static ScanSafetyStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'avoid':
      case 'hindari':
      case 'belum dievaluasi':
      case 'unevaluated':
        return ScanSafetyStatus.avoid;
      case 'caution':
      case 'warning':
      case 'perlu diperhatikan':
        return ScanSafetyStatus.caution;
      case 'safe':
      case 'aman':
      case 'berpotensi cocok':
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
  final int suitableCount; // Berpotensi Cocok
  final int attentionCount; // Perlu diperhatikan
  final int unevaluatedCount; // Belum dievaluasi
  final List<TriggerTagItem> personalTriggers;

  const UserProfileModel({
    required this.uid,
    required this.fullName,
    required this.occupation,
    required this.birthDate,
    required this.avatarUrl,
    required this.activeCondition,
    required this.suitableCount,
    required this.attentionCount,
    required this.unevaluatedCount,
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
    int? suitableCount,
    int? attentionCount,
    int? unevaluatedCount,
    List<TriggerTagItem>? personalTriggers,
  }) {
    return UserProfileModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      occupation: occupation ?? this.occupation,
      birthDate: birthDate ?? this.birthDate,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      activeCondition: activeCondition ?? this.activeCondition,
      suitableCount: suitableCount ?? this.suitableCount,
      attentionCount: attentionCount ?? this.attentionCount,
      unevaluatedCount: unevaluatedCount ?? this.unevaluatedCount,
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
      suitableCount: (json['suitableCount'] as num?)?.toInt() ?? 38,
      attentionCount: (json['attentionCount'] as num?)?.toInt() ?? 16,
      unevaluatedCount: (json['unevaluatedCount'] as num?)?.toInt() ?? 8,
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
      'suitableCount': suitableCount,
      'attentionCount': attentionCount,
      'unevaluatedCount': unevaluatedCount,
      'personalTriggers': personalTriggers.map((e) => e.toJson()).toList(),
    };
  }

  /// Data mock default agar preview UI langsung tampil sesuai grafik evaluasi.
  factory UserProfileModel.mock() {
    return UserProfileModel(
      uid: 'preview-uid-anika',
      fullName: 'Anika Putri',
      occupation: 'Pelajar',
      birthDate: DateTime(2007, 5, 14),
      avatarUrl: 'assets/images/avatar_anika.png',
      activeCondition: 'Maag / Gastritis',
      suitableCount: 7,
      attentionCount: 3,
      unevaluatedCount: 2,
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
        foodName: 'Biskuit Gandum Oat',
        category: 'Camilan Ramah Lambung',
        scannedAt: now.subtract(const Duration(hours: 2)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 130,
      ),
      ScanHistoryItem(
        id: 'scan_02',
        foodName: 'Es Kopi Susu Gula Aren',
        category: 'Minuman Kafein',
        scannedAt: now.subtract(const Duration(hours: 5)),
        status: ScanSafetyStatus.caution,
        matchedTriggers: const ['Kopi Susu'],
        calories: 180,
      ),
      ScanHistoryItem(
        id: 'scan_03',
        foodName: 'Bubur Ayam Polos (Tanpa Sambal)',
        category: 'Sarapan Lembut',
        scannedAt: now.subtract(const Duration(days: 1, hours: 2)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 260,
      ),
      ScanHistoryItem(
        id: 'scan_04',
        foodName: 'Ayam Geprek Sambal Korek',
        category: 'Makanan Pedas & Goreng',
        scannedAt: now.subtract(const Duration(days: 1, hours: 6)),
        status: ScanSafetyStatus.caution,
        matchedTriggers: const ['Pedas', 'Gorengan'],
        calories: 450,
      ),
      ScanHistoryItem(
        id: 'scan_05',
        foodName: 'Keripik Singkong Kemasan',
        category: 'Camilan Tanpa Label Lengkap',
        scannedAt: now.subtract(const Duration(days: 2)),
        status: ScanSafetyStatus.avoid,
        matchedTriggers: const [],
        calories: 190,
      ),
      ScanHistoryItem(
        id: 'scan_06',
        foodName: 'Air Mineral pH Tinggi',
        category: 'Minuman Kemasan',
        scannedAt: now.subtract(const Duration(days: 2, hours: 4)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 0,
      ),
      ScanHistoryItem(
        id: 'scan_07',
        foodName: 'Roti Tawar Gandum Utuh',
        category: 'Sarapan',
        scannedAt: now.subtract(const Duration(days: 3)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 160,
      ),
      ScanHistoryItem(
        id: 'scan_08',
        foodName: 'Bakwan Jagung Goreng',
        category: 'Gorengan',
        scannedAt: now.subtract(const Duration(days: 3, hours: 5)),
        status: ScanSafetyStatus.caution,
        matchedTriggers: const ['Gorengan'],
        calories: 210,
      ),
      ScanHistoryItem(
        id: 'scan_09',
        foodName: 'Pisang Cavendish Matang',
        category: 'Buah Segar',
        scannedAt: now.subtract(const Duration(days: 4)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 105,
      ),
      ScanHistoryItem(
        id: 'scan_10',
        foodName: 'Kue Basah Tradisional',
        category: 'Jajanan Pasar',
        scannedAt: now.subtract(const Duration(days: 4, hours: 6)),
        status: ScanSafetyStatus.avoid,
        matchedTriggers: const [],
        calories: 175,
      ),
      ScanHistoryItem(
        id: 'scan_11',
        foodName: 'Oatmeal Pisang Madu',
        category: 'Sarapan Lembut',
        scannedAt: now.subtract(const Duration(days: 5)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 240,
      ),
      ScanHistoryItem(
        id: 'scan_12',
        foodName: 'Susu Kedelai Rendah Gula',
        category: 'Minuman Nabati',
        scannedAt: now.subtract(const Duration(days: 6)),
        status: ScanSafetyStatus.safe,
        matchedTriggers: const [],
        calories: 110,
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
