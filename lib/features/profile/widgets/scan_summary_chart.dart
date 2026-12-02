import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ScanSummaryChart extends StatelessWidget {
  final int suitableCount;
  final int cautionCount;
  final int unevaluatedCount;

  const ScanSummaryChart({
    super.key,
    required this.suitableCount,
    required this.cautionCount,
    required this.unevaluatedCount,
  });

  @override
  Widget build(BuildContext context) {
    const maxVal = 50.0;
    const chartHeight = 145.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 18, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF2FC).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          SizedBox(
            height: chartHeight,
            child: Stack(
              children: [
                // Garis Grid Horizontal + Label Angka Y (50 - 0)
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [50, 40, 30, 20, 10, 0].map((val) {
                    return Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            '$val',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF33383F),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: const Color(0xFFD0DCEB),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),

                // 3 Batang Grafik
                Padding(
                  padding: const EdgeInsets.only(left: 38, right: 6, bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _ChartBar(
                        value: suitableCount,
                        maxVal: maxVal,
                        maxHeight: chartHeight - 14,
                        color: const Color(0xFFA6F000), // Hijau Lime
                      ),
                      const SizedBox(width: 14),
                      _ChartBar(
                        value: cautionCount,
                        maxVal: maxVal,
                        maxHeight: chartHeight - 14,
                        color: const Color(0xFF0084FF), // Biru Cerah
                      ),
                      const SizedBox(width: 14),
                      _ChartBar(
                        value: unevaluatedCount,
                        maxVal: maxVal,
                        maxHeight: chartHeight - 14,
                        color: const Color(0xFF003875), // Biru Tua
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Label Kategori X di Bawah Batang
          const Padding(
            padding: EdgeInsets.only(left: 34),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _XAxisLabel(text: 'Berpotensi\nCocok'),
                SizedBox(width: 8),
                _XAxisLabel(text: 'Perlu\ndiperhatikan'),
                SizedBox(width: 8),
                _XAxisLabel(text: 'Belum\ndievaluasi'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  final int value;
  final double maxVal;
  final double maxHeight;
  final Color color;

  const _ChartBar({
    required this.value,
    required this.maxVal,
    required this.maxHeight,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0, maxVal.toInt());
    final height = clamped == 0 ? 10.0 : (clamped / maxVal) * maxHeight;

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class _XAxisLabel extends StatelessWidget {
  final String text;
  const _XAxisLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF33383F),
          height: 1.25,
        ),
      ),
    );
  }
}