import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/food_tag_chip.dart';
import '../../../core/widgets/healbite_card.dart';
import '../models/safe_food_data.dart';

class SafeFoodCard extends StatelessWidget {
  final SafeFoodItem item;
  const SafeFoodCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: HealbiteCard(
        padding: const EdgeInsets.all(14),
        borderRadius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FoodTagChip(
                  label: item.tag,
                  backgroundColor: const Color(0xFFE6F7ED),
                  textColor: const Color(0xFF15803D),
                ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1D1F),
                  ),
                ),
                Text(
                  item.note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6F767E),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}