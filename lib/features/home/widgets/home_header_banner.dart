import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class HomeHeaderBanner extends StatelessWidget {
  final String userName;
  final String stomachCondition;
  final List<String> foodTriggers;

  const HomeHeaderBanner({
    super.key,
    required this.userName,
    required this.stomachCondition,
    required this.foodTriggers,
  });

  @override
  Widget build(BuildContext context) {
    final name = userName.trim().split(' ').first;
    final condition = stomachCondition.isEmpty ? 'GERD' : stomachCondition;
    final tip = foodTriggers.isEmpty
        ? 'Isi profil dulu untuk tahu makanan pemicu!'
        : 'Hindari ${foodTriggers.take(2).join(' & ').toLowerCase()} saat perut kosong.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/logo-healbite.png',
          height: 32,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Text(
            'Healbite',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 18),
        RichText(
          text: TextSpan(
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              color: const Color(0xFF1A1D1F),
              height: 1.35,
            ),
            children: [
              TextSpan(
                text:
                    '${DateTime.now().hour < 11
                        ? 'Selamat Pagi!'
                        : DateTime.now().hour < 15
                        ? 'Selamat Siang!'
                        : DateTime.now().hour < 18
                        ? 'Selamat Sore!'
                        : 'Selamat Malam!'} ',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              TextSpan(
                text: name.isEmpty ? 'Teman' : name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Mau makan apa hari ini?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A1D1F),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0055FF), Color(0xFF1D7AFC)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0055FF).withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.health_and_safety_rounded,
                      size: 16,
                      color: Color(0xFF0055FF),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Profil aktif: $condition',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0055FF),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                tip,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
