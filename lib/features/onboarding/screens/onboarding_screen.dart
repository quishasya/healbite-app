// [AREA ANGGOTA 1 - Asya] 6-Step Onboarding Kuesioner Kondisi Lambung
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_option_card.dart';
import '../widgets/onboarding_progress_bar.dart';
import '../widgets/onboarding_trigger_chip.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static const _triggers = [
    '🌶️ Makanan Pedas',
    '☕ Kopi & Kafein',
    '🍋 Makanan Asam',
    '🥤 Minuman Bersoda',
    '🍟 Gorengan & Berlemak',
    '🍫 Cokelat',
    '🥛 Produk Susu',
    '🧄 Bawang & Rempah Tajam',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final controller = ref.read(onboardingProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OnboardingProgressBar(
                currentStep: state.currentStep,
                onBack: controller.previousStep,
                onSkip: state.currentStep == 4 ? controller.nextStep : null,
              ),
              const SizedBox(height: 28),
              Expanded(
                child: SingleChildScrollView(
                  child: _buildStepContent(state, controller),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: (!state.canProceed || state.isSaving)
                    ? null
                    : () async {
                        if (state.currentStep < 5) {
                          controller.nextStep();
                        } else {
                          final ok = await controller.submitToFirestore();
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Gagal menyimpan profil. Coba lagi.')),
                            );
                          }
                        }
                      },
                child: state.isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(state.currentStep == 5 ? 'Selesai' : 'Lanjutkan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(OnboardingState state, OnboardingController controller) {
    switch (state.currentStep) {
      case 0:
        return _questionLayout(
          'Apa kondisi lambung yang paling menggambarkan kamu?',
          'Pilih yang paling sesuai dengan kondisimu saat ini.',
          [
            OnboardingOptionCard(
              title: 'GERD',
              subtitle: 'Asam lambung sering naik ke kerongkongan',
              isSelected: state.stomachCondition == 'GERD',
              onTap: () => controller.selectCondition('GERD'),
            ),
            OnboardingOptionCard(
              title: 'Maag / Gastritis',
              subtitle: 'Perih atau nyeri di ulu hati',
              isSelected: state.stomachCondition == 'Maag / Gastritis',
              onTap: () => controller.selectCondition('Maag / Gastritis'),
            ),
            OnboardingOptionCard(
              title: 'Lambung Sensitif',
              subtitle: 'Mudah kembung atau mual setelah makan tertentu',
              isSelected: state.stomachCondition == 'Lambung Sensitif',
              onTap: () => controller.selectCondition('Lambung Sensitif'),
            ),
            OnboardingOptionCard(
              title: 'Belum Pasti / Jaga-Jaga',
              subtitle: 'Ingin mulai memilih jajanan yang ramah lambung',
              isSelected: state.stomachCondition == 'Belum Pasti',
              onTap: () => controller.selectCondition('Belum Pasti'),
            ),
          ],
        );
      case 1:
        return _questionLayout(
          'Seberapa sering keluhan lambungmu kambuh?',
          'Ini membantu kami menyesuaikan tingkat kewaspadaan bahan.',
          ['Hampir setiap hari', 'Beberapa kali seminggu', 'Sesekali saja', 'Jarang / saat salah makan']
              .map((opt) => OnboardingOptionCard(
                    title: opt,
                    isSelected: state.symptomFrequency == opt,
                    onTap: () => controller.selectFrequency(opt),
                  ))
              .toList(),
        );
      case 2:
        return _questionLayout(
          'Apakah kondisimu sudah didiagnosis dokter?',
          'Informasi ini membantu konteks riwayat kesehatanmu.',
          ['Ya, sudah diperiksa dokter', 'Belum, berdasarkan gejala yang dirasakan']
              .map((opt) => OnboardingOptionCard(
                    title: opt,
                    isSelected: state.diagnosisStatus == opt,
                    onTap: () => controller.selectDiagnosis(opt),
                  ))
              .toList(),
        );
      case 3:
        return _questionLayout(
          'Bagaimana kebiasaan jajan atau ngemilmu?',
          'Kami akan menyesuaikan tips konsumsi jajanan harianmu.',
          ['Sering jajan hampir tiap hari', 'Sesekali saat istirahat / nongkrong', 'Jarang jajan kemasan']
              .map((opt) => OnboardingOptionCard(
                    title: opt,
                    isSelected: state.snackingHabit == opt,
                    onTap: () => controller.selectSnacking(opt),
                  ))
              .toList(),
        );
      case 4:
        return _questionLayout(
          'Makanan atau minuman apa yang paling sering memicu keluhan?',
          'Pilih semua yang membuat lambungmu tidak nyaman.',
          [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _triggers
                  .map((t) => OnboardingTriggerChip(
                        label: t,
                        isSelected: state.foodTriggers.contains(t),
                        onTap: () => controller.toggleTrigger(t),
                      ))
                  .toList(),
            ),
          ],
        );
      default:
        return _questionLayout(
          'Apa tujuan utamamu menggunakan Healbite?',
          'Kami akan memprioritaskan informasi yang paling kamu butuhkan.',
          [
            'Cek keamanan jajanan sebelum beli',
            'Menghindari makanan pemicu kambuh',
            'Mencari alternatif camilan ramah lambung',
          ]
              .map((opt) => OnboardingOptionCard(
                    title: opt,
                    isSelected: state.usageGoal == opt,
                    onTap: () => controller.selectGoal(opt),
                  ))
              .toList(),
        );
    }
  }

  Widget _questionLayout(String title, String subtitle, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),
        ...children,
      ],
    );
  }
}