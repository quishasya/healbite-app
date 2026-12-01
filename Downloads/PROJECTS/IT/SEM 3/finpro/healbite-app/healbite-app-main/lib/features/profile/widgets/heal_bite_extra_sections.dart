// lib/features/profile/widgets/heal_bite_extra_sections.dart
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
            color: Colors.black.withValues(alpha: 0.03),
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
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
                      thumbColor: const WidgetStatePropertyAll<Color>(
                        Colors.white,
                      ),
                      trackColor: WidgetStateProperty.resolveWith<Color>(
                        (states) => states.contains(WidgetState.selected)
                            ? const Color(0xFF0066FF)
                            : const Color(0xFFD1D5DB),
                      ),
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
        bgColor = const Color(0xFFECFCCB);
        textColor = const Color(0xFF3F6212);
        break;
      case ScanSafetyStatus.caution:
        bgColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF1D4ED8);
        break;
      case ScanSafetyStatus.avoid:
        bgColor = const Color(0xFFE2E8F0);
        textColor = const Color(0xFF0F172A);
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

/// Modal Bottom Sheet untuk Riwayat Scan Lengkap dengan filter sesuai kategori grafik
void showFullScanHistorySheet(
  BuildContext context,
  List<ScanHistoryItem> items, {
  ScanSafetyStatus? initialFilter,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      ScanSafetyStatus? activeFilter = initialFilter;

      return StatefulBuilder(
        builder: (context, setModalState) {
          final filteredItems = activeFilter == null
              ? items
              : items.where((e) => e.status == activeFilter).toList();

          final safeCount =
              items.where((e) => e.status == ScanSafetyStatus.safe).length;
          final cautionCount =
              items.where((e) => e.status == ScanSafetyStatus.caution).length;
          final avoidCount =
              items.where((e) => e.status == ScanSafetyStatus.avoid).length;

          return DraggableScrollableSheet(
            initialChildSize: 0.74,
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
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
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
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Row(
                      children: [
                        _HistoryFilterChip(
                          label: 'Semua (${items.length})',
                          isSelected: activeFilter == null,
                          selectedColor: const Color(0xFF111827),
                          onTap: () => setModalState(() => activeFilter = null),
                        ),
                        const SizedBox(width: 8),
                        _HistoryFilterChip(
                          label: 'Berpotensi Cocok ($safeCount)',
                          isSelected: activeFilter == ScanSafetyStatus.safe,
                          selectedColor: const Color(0xFF3F6212),
                          onTap: () => setModalState(
                            () => activeFilter = ScanSafetyStatus.safe,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _HistoryFilterChip(
                          label: 'Perlu diperhatikan ($cautionCount)',
                          isSelected: activeFilter == ScanSafetyStatus.caution,
                          selectedColor: const Color(0xFF007BFF),
                          onTap: () => setModalState(
                            () => activeFilter = ScanSafetyStatus.caution,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _HistoryFilterChip(
                          label: 'Belum dievaluasi ($avoidCount)',
                          isSelected: activeFilter == ScanSafetyStatus.avoid,
                          selectedColor: const Color(0xFF083B66),
                          onTap: () => setModalState(
                            () => activeFilter = ScanSafetyStatus.avoid,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(20),
                      itemCount: filteredItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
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
                                          ? '${item.category} \u2022 ${item.calories} kkal'
                                          : 'Pemicu: ${item.matchedTriggers.join(", ")} \u2022 ${item.calories} kkal',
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
    },
  );
}

class _HistoryFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _HistoryFilterChip({
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }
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
