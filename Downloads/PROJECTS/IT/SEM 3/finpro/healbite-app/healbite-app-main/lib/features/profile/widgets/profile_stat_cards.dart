// lib/features/profile/widgets/profile_stat_cards.dart
import 'package:flutter/material.dart';

class ProfileStatCards extends StatelessWidget {
  final int weeklyScanCount;
  final int riskyScanCount;
  final VoidCallback? onTapWeeklyCard;
  final VoidCallback? onTapRiskyCard;

  const ProfileStatCards({
    super.key,
    required this.weeklyScanCount,
    required this.riskyScanCount,
    this.onTapWeeklyCard,
    this.onTapRiskyCard,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatCard(
              value: weeklyScanCount.toString(),
              valueColor: const Color(0xFF0066FF),
              caption: 'Makanan di-scan minggu ini',
              onTap: onTapWeeklyCard,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              value: riskyScanCount.toString(),
              valueColor: const Color(0xFFF97316),
              caption: 'Perlu diperhatikan',
              onTap: onTapRiskyCard,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final Color valueColor;
  final String caption;
  final VoidCallback? onTap;

  const _StatCard({
    required this.value,
    required this.valueColor,
    required this.caption,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const borderRadius = BorderRadius.all(Radius.circular(18));

    return Material(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(
              color: const Color(0xFF93C5FD),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                caption,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}