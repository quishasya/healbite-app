import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/food_tag_chip.dart';
import '../../../core/widgets/healbite_card.dart';

class DailyTriggerReminder extends StatelessWidget {
  final List<String> triggers;

  const DailyTriggerReminder({
    super.key,
    required this.triggers,
  });

  @override
  Widget build(BuildContext context) {
    final displayTriggers =
        triggers.isEmpty ? ['Kopi Susu', 'Gorengan', 'Pedas'] : triggers;

    return HealbiteCard(
      backgroundColor: const Color(0xFFFFFBF2),
      borderColor: const Color(0xFFFFE4A3),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: Color(0xFFD97706),
              ),
              const SizedBox(width: 6),
              Text(
                'Hindari Pemicu Lambungmu',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF92400E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: displayTriggers
                .map(
                  (item) => FoodTagChip(
                    label: item,
                    backgroundColor: const Color(0xFFFEF3C7),
                    textColor: const Color(0xFF92400E),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}