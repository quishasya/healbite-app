import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

class StomachHealthCard extends StatelessWidget {
  final List<String> triggers;
  final String specialNote;
  final VoidCallback onEditTap;
  final VoidCallback onAddTriggerTap;
  final ValueChanged<String> onRemoveTrigger;

  const StomachHealthCard({
    super.key,
    required this.triggers,
    required this.specialNote,
    required this.onEditTap,
    required this.onAddTriggerTap,
    required this.onRemoveTrigger,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD6E4FF), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card + Tombol Ubah
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profil Kesehatan Lambung',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1D1F),
                ),
              ),
              GestureDetector(
                onTap: onEditTap,
                child: Text(
                  'Ubah',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Subjudul Pemicu Pribadi
          Text(
            'Pemicu Pribadi',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6F767E),
            ),
          ),
          const SizedBox(height: 10),

          // Wrap Chips Pemicu + Tombol + Tambah
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...triggers.asMap().entries.map((entry) {
                final index = entry.key;
                final label = entry.value;
                // Variasi warna pill lembut seperti di desain (biru muda & peach muda)
                final isBlueTint = index % 3 == 0;
                final chipBg = isBlueTint
                    ? const Color(0xFFDCE7FA)
                    : const Color(0xFFFCE8D5);

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF272B30),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => onRemoveTrigger(label),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 15,
                          color: Color(0xFF535862),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Tombol "+ Tambah"
              InkWell(
                onTap: onAddTriggerTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary, width: 1.2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Tambah',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Subjudul Catatan Khusus
          Text(
            'Catatan Khusus',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6F767E),
            ),
          ),
          const SizedBox(height: 8),

          // Kotak Catatan Khusus
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD6E4FF)),
            ),
            child: Text(
              specialNote.trim().isEmpty
                  ? '“Mual kalau minum kopi saat perut kosong”'
                  : '“${specialNote.trim()}”',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}