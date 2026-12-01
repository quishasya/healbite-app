// lib/features/profile/widgets/profile_header_section.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';

class ProfileHeaderSection extends StatelessWidget {
  final UserProfileModel profile;
  final VoidCallback onTapEditProfile;
  final VoidCallback? onTapConditionBadge;

  const ProfileHeaderSection({
    super.key,
    required this.profile,
    required this.onTapEditProfile,
    this.onTapConditionBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Profil Saya',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _EditableAvatar(
              avatarUrl: profile.avatarUrl,
              name: profile.fullName,
              onTap: onTapEditProfile,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          profile.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: onTapEditProfile,
                        borderRadius: BorderRadius.circular(999),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 17,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    profile.subtitleInfo,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: onTapConditionBadge,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: const Color(0xFF8EC5FF),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Profil Aktif: ${profile.activeCondition}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EditableAvatar extends StatelessWidget {
  final String avatarUrl;
  final String name;
  final VoidCallback onTap;

  const _EditableAvatar({
    required this.avatarUrl,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE0ECFF),
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: _buildImage(),
            ),
          ),
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFF0066FF),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (avatarUrl.startsWith('http')) {
      return Image.network(
        avatarUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _FallbackInitials(name: name),
      );
    }
    if (avatarUrl.startsWith('assets/')) {
      return Image.asset(
        avatarUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _FallbackInitials(name: name),
      );
    }
    if (avatarUrl.isNotEmpty && !avatarUrl.startsWith('preset:')) {
      return Image.file(
        File(avatarUrl),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _FallbackInitials(name: name),
      );
    }
    return _FallbackInitials(name: name, presetKey: avatarUrl);
  }
}

class _FallbackInitials extends StatelessWidget {
  final String name;
  final String presetKey;

  const _FallbackInitials({
    required this.name,
    this.presetKey = '',
  });

  String _computeInitials(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return 'HB';

    final parts = trimmed.split(RegExp(r'\s+')).take(2);
    final result = parts
        .map((part) => part.isNotEmpty ? part.runes.first : null)
        .whereType<int>()
        .map((rune) => String.fromCharCode(rune).toUpperCase())
        .join();

    return result.isEmpty ? 'HB' : result;
  }

  @override
  Widget build(BuildContext context) {
    final initials = _computeInitials(name);
    final (bg, fg) = switch (presetKey) {
      'preset:peach' => (const Color(0xFFFFEDD5), const Color(0xFFC2410C)),
      'preset:mint' => (const Color(0xFFDCFCE7), const Color(0xFF15803D)),
      _ => (const Color(0xFFDBEAFE), const Color(0xFF1D4ED8)),
    };

    return Container(
      color: bg,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}