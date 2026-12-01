// lib/features/profile/widgets/stomach_health_card.dart
import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';

class StomachHealthCard extends StatelessWidget {
  final List<TriggerTagItem> triggers;
  final VoidCallback onTapEditCondition;
  final ValueChanged<String> onRemoveTrigger;
  final VoidCallback onTapAddTrigger;

  const StomachHealthCard({
    super.key,
    required this.triggers,
    required this.onTapEditCondition,
    required this.onRemoveTrigger,
    required this.onTapAddTrigger,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Profil Kesehatan Lambung',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              TextButton(
                onPressed: onTapEditCondition,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0066FF),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  minimumSize: const Size(44, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Ubah',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Pemicu Pribadi',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...triggers.map(
                (trigger) => _TriggerChip(
                  item: trigger,
                  onRemove: () => onRemoveTrigger(trigger.id),
                ),
              ),
              _AddTriggerButton(onTap: onTapAddTrigger),
            ],
          ),
        ],
      ),
    );
  }
}

class _TriggerChip extends StatelessWidget {
  final TriggerTagItem item;
  final VoidCallback onRemove;

  const _TriggerChip({
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (item.tone) {
      TriggerTone.coolSlate => (
          const Color(0xFFE5EDF8),
          const Color(0xFF334155),
        ),
      _ => (
          const Color(0xFFFCE8D5),
          const Color(0xFF475569),
        ),
    };

    return Container(
      padding: const EdgeInsets.only(left: 14, right: 8, top: 7, bottom: 7),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: textColor.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTriggerButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddTriggerButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    const pillRadius = BorderRadius.all(Radius.circular(999));

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      borderRadius: pillRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: pillRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: pillRadius,
            border: Border.all(
              color: const Color(0xFF3B82F6),
              width: 1.2,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_rounded,
                size: 17,
                color: Color(0xFF0066FF),
              ),
              SizedBox(width: 4),
              Text(
                'Tambah',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0066FF),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}