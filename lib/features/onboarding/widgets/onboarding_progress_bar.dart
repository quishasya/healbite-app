import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class OnboardingProgressBar extends StatelessWidget {
  final int currentStep; // 0..5
  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  const OnboardingProgressBar({
    super.key,
    required this.currentStep,
    this.onBack,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (currentStep > 0)
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          )
        else
          const SizedBox(width: 18),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (currentStep + 1) / 6,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5EAF2),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: 12),
        if (onSkip != null)
          GestureDetector(
            onTap: onSkip,
            child: const Text(
              'Lewati',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          )
        else
          const SizedBox(width: 40),
      ],
    );
  }
}