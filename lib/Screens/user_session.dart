import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  UserSession._();

  static const String _keyUserId = 'session_user_id';
  static const String _keyUserName = 'session_user_name';
  static const String _keyAvatarPath = 'session_avatar_path';
  static const String _defaultUserName = 'Yasemin';

  static final ValueNotifier<int?> userId = ValueNotifier<int?>(null);
  static final ValueNotifier<String?> avatarPath = ValueNotifier<String?>(null);
  static final ValueNotifier<String> userName = ValueNotifier<String>(
    _defaultUserName,
  );

  static Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    final savedId = prefs.getInt(_keyUserId);
    final savedName = prefs.getString(_keyUserName)?.trim();
    final savedAvatar = prefs.getString(_keyAvatarPath);

    userId.value = (savedId != null && savedId > 0) ? savedId : null;
    userName.value = (savedName != null && savedName.isNotEmpty)
        ? savedName
        : _defaultUserName;
    avatarPath.value = (savedAvatar != null && savedAvatar.trim().isNotEmpty)
        ? savedAvatar
        : null;
  }

  static Future<void> setSession({
    required int id,
    String? name,
    String? selectedAvatarPath,
  }) async {
    userId.value = id;

    final trimmedName = name?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      userName.value = trimmedName;
    }

    if (selectedAvatarPath != null) {
      avatarPath.value = selectedAvatarPath.trim().isEmpty
          ? null
          : selectedAvatarPath;
    }

    await _persist();
  }

  static Future<void> updateProfile({
    required String name,
    String? selectedAvatarPath,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isNotEmpty) {
      userName.value = trimmedName;
    }

    avatarPath.value =
        (selectedAvatarPath != null && selectedAvatarPath.trim().isNotEmpty)
        ? selectedAvatarPath
        : null;

    await _persist();
  }

  static Future<void> clearAvatar() async {
    avatarPath.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAvatarPath);
  }

  static Future<void> clearSession() async {
    userId.value = null;
    avatarPath.value = null;
    userName.value = _defaultUserName;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyAvatarPath);
    await prefs.setString(_keyUserName, _defaultUserName);
  }

  static Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();

    final currentId = userId.value;
    if (currentId != null && currentId > 0) {
      await prefs.setInt(_keyUserId, currentId);
    } else {
      await prefs.remove(_keyUserId);
    }

    await prefs.setString(_keyUserName, userName.value);

    final currentAvatar = avatarPath.value;
    if (currentAvatar != null && currentAvatar.trim().isNotEmpty) {
      await prefs.setString(_keyAvatarPath, currentAvatar);
    } else {
      await prefs.remove(_keyAvatarPath);
    }
  }
}
