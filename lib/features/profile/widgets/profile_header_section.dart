import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class ProfileHeaderSection extends StatelessWidget {
  final String name;
  final String occupation;
  final String age;
  final String stomachCondition;
  final String? photoUrl;

  const ProfileHeaderSection({
    super.key,
    required this.name,
    required this.occupation,
    required this.age,
    required this.stomachCondition,
    this.photoUrl,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (occupation.trim().isNotEmpty) occupation.trim(),
      if (age.trim().isNotEmpty) '${age.trim()} tahun',
    ];
    final subtitleText =
        subtitleParts.isEmpty ? 'Pelajar • 19 tahun' : subtitleParts.join(' • ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Avatar Bulat
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFEAF2FF),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipOval(
            child: (photoUrl != null && photoUrl!.isNotEmpty)
                ? Image.network(photoUrl!, fit: BoxFit.cover)
                : Image.asset(
                    'assets/mascot-healbite.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'K',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 16),

        // Nama, Subjudul, dan Pill Badge Kondisi Lambung
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? 'Kinan' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1D1F),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitleText,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6F767E),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  'Profil Aktif: ${stomachCondition.isEmpty ? 'Maag / Gastritis' : stomachCondition}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}