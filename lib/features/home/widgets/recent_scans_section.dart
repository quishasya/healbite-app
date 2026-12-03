
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/food_tag_chip.dart';
import '../../../core/widgets/healbite_card.dart';

class RecentScansSection extends StatelessWidget {
  final String uid;

  const RecentScansSection({
    super.key,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('scan_history')
        .orderBy('createdAt', descending: true)
        .limit(3)
        .snapshots();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Riwayat Scan Terakhir',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A1D1F),
          ),
        ),
        const SizedBox(height: 12),

        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: stream,
          builder: (context, snapshot) {

            // Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Error
            if (snapshot.hasError) {
              return const Text('Gagal memuat riwayat scan.');
            }

            final docs = snapshot.data?.docs ?? [];

            // Empty state
            if (docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text('Belum ada riwayat scan.'),
                ),
              );
            }

            return Column(
              children: docs.map((doc) {
                final data = doc.data();

                final name =
                    (data['foodName'] ?? 'Makanan').toString();

                final status =
                    (data['status'] ?? 'Aman').toString();

                final isSafe = status.toLowerCase() == 'aman' ||
                    status.toLowerCase() == 'cocok';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: HealbiteCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    borderRadius: 16,
                    child: Row(
                      children: [
                        Icon(
                          isSafe
                              ? Icons.check_circle_rounded
                              : Icons.error_rounded,
                          color: isSafe
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFEA580C),
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1D1F),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FoodTagChip(
                          label: isSafe ? 'Aman' : 'Waspada',
                          backgroundColor: isSafe
                              ? const Color(0xFFE6F7ED)
                              : const Color(0xFFFFEDD5),
                          textColor: isSafe
                              ? const Color(0xFF15803D)
                              : const Color(0xFFC2410C),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
