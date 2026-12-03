import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class StomachStatusBadge extends StatelessWidget {
  final String condition;
  final bool showIcon;
  final bool showBorder;

  const StomachStatusBadge({
    super.key,
    required this.condition,
    this.showIcon = false,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final label = condition.trim().isEmpty ? 'GERD' : condition.trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(20),
        border: showBorder
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.35))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            const Icon(
              Icons.health_and_safety_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              'Profil Aktif: $label',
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
    );
  }
}