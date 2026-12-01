// lib/features/profile/widgets/profile_stat_cards.dart
// Grafik batang evaluasi makanan (Berpotensi Cocok, Perlu diperhatikan, Belum dievaluasi)
// sesuai desain UI referensi terbaru dengan Material 3 & Flutter terbaru.

import 'dart:math' as math;
import 'package:flutter/material.dart';

class ProfileEvaluationChartCard extends StatelessWidget {
  final int suitableCount;
  final int attentionCount;
  final int unevaluatedCount;
  final VoidCallback? onTapSuitable;
  final VoidCallback? onTapAttention;
  final VoidCallback? onTapUnevaluated;

  const ProfileEvaluationChartCard({
    super.key,
    required this.suitableCount,
    required this.attentionCount,
    required this.unevaluatedCount,
    this.onTapSuitable,
    this.onTapAttention,
    this.onTapUnevaluated,
  });

  @override
  Widget build(BuildContext context) {
    final int maxDataValue = math.max(
      suitableCount,
      math.max(attentionCount, unevaluatedCount),
    );
    // Skala sumbu-Y menyesuaikan otomatis jumlah riwayat scan dengan 6 titik rapi (0..yMax).
    final int step = maxDataValue <= 5
        ? 1
        : maxDataValue <= 10
            ? 2
            : maxDataValue <= 25
                ? 5
                : maxDataValue <= 50
                    ? 10
                    : (maxDataValue / 5).ceil();
    final int yMax = step * 5;
    final List<int> yTicks = List<int>.generate(6, (i) => yMax - (i * step));

    const double plotHeight = 160;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 18, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3FB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          SizedBox(
            height: plotHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Kolom angka sumbu-Y (50, 40, 30, 20, 10, 0)
                SizedBox(
                  width: 28,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: yTicks
                        .map(
                          (tick) => Text(
                            '$tick',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1F2937),
                              height: 1.0,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(width: 10),
                // Area garis grid horizontal + 3 batang grafik
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          // 6 garis grid horizontal sejajar dengan label Y-axis
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List<Widget>.generate(
                                  6,
                                  (_) => Container(
                                    height: 1,
                                    color: const Color(0xFFD5DCE8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // 3 Batang Vertikal menempel di baseline 0
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 5, bottom: 5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: _ChartBar(
                                      value: suitableCount,
                                      maxValue: yMax,
                                      color: const Color(0xFFA6F000),
                                      onTap: onTapSuitable,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _ChartBar(
                                      value: attentionCount,
                                      maxValue: yMax,
                                      color: const Color(0xFF007BFF),
                                      onTap: onTapAttention,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _ChartBar(
                                      value: unevaluatedCount,
                                      maxValue: yMax,
                                      color: const Color(0xFF083B66),
                                      onTap: onTapUnevaluated,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Label kategori di bawah masing-masing batang
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              SizedBox(width: 38),
              Expanded(
                child: Text(
                  'Berpotensi\nCocok',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                    height: 1.25,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Perlu\ndiperhatikan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                    height: 1.25,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Belum\ndievaluasi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  final int value;
  final int maxValue;
  final Color color;
  final VoidCallback? onTap;

  const _ChartBar({
    required this.value,
    required this.maxValue,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double ratio =
        maxValue <= 0 ? 0.0 : (value / maxValue).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double barHeight =
            value == 0 ? 0 : math.max(12, constraints.maxHeight * ratio);

        return Align(
          alignment: Alignment.bottomCenter,
          child: Semantics(
            label: '$value item',
            button: onTap != null,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                width: double.infinity,
                height: barHeight,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
