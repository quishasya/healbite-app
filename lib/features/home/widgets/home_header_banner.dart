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

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return 'Selamat Pagi!';
    if (hour >= 11 && hour < 15) return 'Selamat Siang!';
    if (hour >= 15 && hour < 18) return 'Selamat Sore!';
    return 'Selamat Malam!';
  }

  String _getDynamicTip() {
    if (foodTriggers.isEmpty) {
      return 'Hindari kopi susu saat perut kosong & makanan pedas.';
    }
    final joined = foodTriggers.take(2).join(' & ').toLowerCase();
    return 'Hindari $joined saat perut kosong agar lambung tetap nyaman.';
  }

  @override
  Widget build(BuildContext context) {
    final firstName = userName.trim().split(' ').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Logo Header Healbite
        Image.asset(
          'assets/auth-header.png',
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

        // 2. Sapaan + Nama User & Pertanyaan Utama
        RichText(
          text: TextSpan(
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              color: const Color(0xFF1A1D1F),
              height: 1.35,
            ),
            children: [
              TextSpan(
                text: '${_getGreeting()} ',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              TextSpan(
                text: firstName.isEmpty ? 'Teman' : firstName,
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

        // 3. Banner Biru Profil Aktif + Maskot
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 125, 20),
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
                  // Pill Badge "Profil aktif: GERD"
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
                            'Profil aktif: ${stomachCondition.isEmpty ? 'GERD' : stomachCondition}',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0055FF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Teks Peringatan / Tips Harian
                  Text(
                    _getDynamicTip(),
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

            // Ilustrasi Maskot di Pojok Kanan Bawah (agak keluar dari box seperti Figma)
            Positioned(
              right: 4,
              bottom: -6,
              child: Image.asset(
                'assets/mascot-home.png',
                width: 118,
                height: 118,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/mascot-healbite.png',
                  width: 110,
                  height: 110,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}