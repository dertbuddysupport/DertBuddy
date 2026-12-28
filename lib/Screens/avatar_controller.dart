import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dertbuddy/Screens/user_session.dart';

class AvatarOption {
  final String id;
  final String label;
  final String emoji;
  final Color badgeColor;

  const AvatarOption({
    required this.id,
    required this.label,
    required this.emoji,
    required this.badgeColor,
  });
}

class AppAvatarController {
  static const String _avatarIdKey = 'selected_avatar_id';

  static const List<AvatarOption> options = [
    AvatarOption(
      id: 'moon',
      label: 'Gece Kuşu',
      emoji: '🌙',
      badgeColor: Color(0xFF7B82C4),
    ),
    AvatarOption(
      id: 'coffee',
      label: 'Sıcak Kahve',
      emoji: '☕',
      badgeColor: Color(0xFF9E7B68),
    ),
    AvatarOption(
      id: 'sprout',
      label: 'Yeni Başlangıç',
      emoji: '🌱',
      badgeColor: Color(0xFF6BA38A),
    ),
    AvatarOption(
      id: 'star',
      label: 'Umut',
      emoji: '✨',
      badgeColor: Color(0xFFB589C9),
    ),
    AvatarOption(
      id: 'cat',
      label: 'Sakin Kedi',
      emoji: '🐱',
      badgeColor: Color(0xFFD18E7A),
    ),
    AvatarOption(
      id: 'heart',
      label: 'Yanındayım',
      emoji: '💜',
      badgeColor: Color(0xFF8C7AE6),
    ),
  ];

  static final ValueNotifier<AvatarOption> selectedAvatar =
      ValueNotifier<AvatarOption>(options.first);

  static AvatarOption byId(String? id) {
    if (id == null || id.isEmpty) return options.first;
    for (final item in options) {
      if (item.id == id) return item;
    }
    return options.first;
  }

  static Future<void> loadSavedAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(_avatarIdKey);
    final resolved = byId(savedId);
    selectedAvatar.value = resolved;

    if (UserSession.avatarPath.value == null) {
      UserSession.avatarPath.value = resolved.id;
    }
  }

  static Future<void> selectAvatar(AvatarOption option) async {
    selectedAvatar.value = option;
    UserSession.updateProfile(
      name: UserSession.userName.value,
      selectedAvatarPath: option.id,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_avatarIdKey, option.id);
  }
}

class UserAvatarBadge extends StatelessWidget {
  final double radius;
  final AvatarOption? avatar;

  const UserAvatarBadge({super.key, this.radius = 20, this.avatar});

  Widget _buildEmojiCircle(AvatarOption option) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: option.badgeColor.withValues(alpha: 0.18),
      child: Text(option.emoji, style: TextStyle(fontSize: radius * 0.95)),
    );
  }

  Widget _buildAssetCircle(String assetPath, AvatarOption fallbackOption) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: fallbackOption.badgeColor.withValues(alpha: 0.18),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Text(
            fallbackOption.emoji,
            style: TextStyle(fontSize: radius * 0.95),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (avatar != null) {
      return _buildEmojiCircle(avatar!);
    }

    return ValueListenableBuilder<String?>(
      valueListenable: UserSession.avatarPath,
      builder: (context, sessionAvatarPath, _) {
        return ValueListenableBuilder<AvatarOption>(
          valueListenable: AppAvatarController.selectedAvatar,
          builder: (context, currentAvatar, _) {
            final path = sessionAvatarPath?.trim();
            if (path != null && path.isNotEmpty) {
              if (path.startsWith('assets/') || path.contains('/')) {
                return _buildAssetCircle(path, currentAvatar);
              }
              final matchedOption = AppAvatarController.byId(path);
              return _buildEmojiCircle(matchedOption);
            }
            return _buildEmojiCircle(currentAvatar);
          },
        );
      },
    );
  }
}
