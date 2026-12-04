import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/healbite_card.dart';

class RecentScansSection extends StatelessWidget {
  final String uid;
  const RecentScansSection({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Riwayat Scan Terakhir', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1A1D1F))),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('scan_history').orderBy('timestamp', descending: true).limit(5).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator(strokeWidth: 2)));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return HealbiteCard(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  const Icon(Icons.history_rounded, color: Colors.grey, size: 24),
                  const SizedBox(width: 12),
                  Text('Belum ada riwayat scan makanan.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF6F767E), fontWeight: FontWeight.w500)),
                ]),
              );
            }

            final docs = snapshot.data!.docs;
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;
                final foodName = data['foodName'] ?? 'Makanan';
                final status = data['status'] ?? 'Aman';
                final isAman = status.toString().toLowerCase() == 'aman';

                return HealbiteCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(children: [
                          const Icon(Icons.restaurant_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              foodName,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1A1D1F)),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isAman ? const Color(0xFFE6F7ED) : const Color(0xFFFFF8EC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          status,
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: isAman ? const Color(0xFF15803D) : const Color(0xFFB45309)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}