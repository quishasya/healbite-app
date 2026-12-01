// lib/features/profile/screens/profile_screen.dart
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
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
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
                  RadioGroup<String>(
                    groupValue: selected,
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => selected = value);
                      }
                    },
                    child: Column(
                      children: options
                          .map(
                            (option) => RadioListTile<String>(
                              value: option,
                              activeColor: const Color(0xFF0066FF),
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                option,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await onSave(selected);
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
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

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetContext) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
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
                  onSubmitted: (val) async {
                    final trimmed = val.trim();
                    if (trimmed.isNotEmpty) {
                      await onAdd(trimmed);
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                      }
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
                      onPressed: () async {
                        await onAdd(item);
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final value = textController.text.trim();
                      if (value.isNotEmpty) {
                        await onAdd(value);
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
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
    } finally {
      textController.dispose();
    }
  }

  Future<void> _confirmLogout(
    BuildContext context,
    Future<void> Function() onLogout,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari HealBite?'),
        content: const Text(
          'Anda perlu masuk kembali untuk mengakses riwayat scan dan profil lambung Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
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