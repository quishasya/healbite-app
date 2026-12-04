import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/safe_food_data.dart';
import 'safe_food_card.dart';

class SafeFoodRecommendations extends StatelessWidget {
  final String stomachCondition;
  const SafeFoodRecommendations({super.key, required this.stomachCondition});

  @override
  Widget build(BuildContext context) {
    final items = SafeFoodItem.byCondition(stomachCondition);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rekomendasi Ramah Lambung',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A1D1F),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 138,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, index) => SafeFoodCard(item: items[index]),
          ),
        ),
      ],
    );
  }
}