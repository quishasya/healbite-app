import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/food_tag_chip.dart';
import '../../../core/widgets/healbite_card.dart';

class SafeFoodRecommendations extends StatelessWidget {
  const SafeFoodRecommendations({super.key});

  static const _items = [
    (
      title: 'Oatmeal Hangat',
      note: 'Serat larut bantu serap asam lambung',
      tag: 'Aman Pagi',
      icon: Icons.rice_bowl_rounded,
    ),
    (
      title: 'Pisang Kepok',
      note: 'Rendah asam & melapisi dinding lambung',
      tag: 'Camilan Aman',
      icon: Icons.eco_rounded,
    ),
    (
      title: 'Sup Ayam Bening',
      note: 'Hangat, tanpa santan & minim minyak',
      tag: 'Makan Siang',
      icon: Icons.soup_kitchen_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = _items[index];
              return SizedBox(
                width: 210,
                child: HealbiteCard(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF2FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              item.icon,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                          FoodTagChip(
                            label: item.tag,
                            backgroundColor: const Color(0xFFE6F7ED),
                            textColor: const Color(0xFF15803D),
                          ),
                        ],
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
                          const SizedBox(height: 2),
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
            },
          ),
        ),
      ],
    );
  }
}