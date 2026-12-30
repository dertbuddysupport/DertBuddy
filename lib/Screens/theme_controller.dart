import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AppThemeController {
  static const String _baseUrl = 'http://localhost:5005';
  static const String _themeKeyPrefix = 'is_dark_mode';
  static const String _activeUserIdKey = 'active_user_id';
  static const Duration _requestTimeout = Duration(seconds: 8);

  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier<ThemeMode>(
    ThemeMode.light,
  );

  static bool _isValidUserId(int? userId) => userId != null && userId > 0;

  static String _keyForUser(int? userId) =>
      _isValidUserId(userId) ? '${_themeKeyPrefix}_$userId' : _themeKeyPrefix;

  static Future<void> loadSavedTheme({int? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    final resolvedUserId = _isValidUserId(userId)
        ? userId
        : prefs.getInt(_activeUserIdKey);

    final bool isDark;
    if (_isValidUserId(resolvedUserId)) {
      await prefs.setInt(_activeUserIdKey, resolvedUserId!);
      isDark = prefs.getBool(_keyForUser(resolvedUserId)) ?? false;
    } else {
      isDark = prefs.getBool(_themeKeyPrefix) ?? false;
    }

    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> syncFromLogin({
    required int userId,
    required bool serverIsDarkMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_activeUserIdKey, userId);
    await prefs.setBool(_keyForUser(userId), serverIsDarkMode);
    themeMode.value = serverIsDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<bool?> fetchServerTheme({
    required int userId,
    String? bearerToken,
  }) async {
    if (!_isValidUserId(userId)) return null;

    try {
      final uri = Uri.parse('$_baseUrl/api/users/$userId/theme');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (bearerToken != null && bearerToken.isNotEmpty)
          'Authorization': 'Bearer $bearerToken',
      };

      final response = await http
          .get(uri, headers: headers)
          .timeout(_requestTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['isDarkMode'] is bool) {
        final serverDark = decoded['isDarkMode'] as bool;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_keyForUser(userId), serverDark);
        if (prefs.getInt(_activeUserIdKey) == userId) {
          themeMode.value = serverDark ? ThemeMode.dark : ThemeMode.light;
        }
        return serverDark;
      }
      return null;
    } catch (e) {
      debugPrint('THEME FETCH ERROR: $e');
      return null;
    }
  }

  static Future<bool> toggleDarkMode(
    bool isDark, {
    int? userId,
    String? bearerToken,
    bool syncWithServer = true,
  }) async {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;

    final prefs = await SharedPreferences.getInstance();
    final resolvedUserId = _isValidUserId(userId)
        ? userId
        : prefs.getInt(_activeUserIdKey);

    final bool saved;
    if (_isValidUserId(resolvedUserId)) {
      await prefs.setInt(_activeUserIdKey, resolvedUserId!);
      saved = await prefs.setBool(_keyForUser(resolvedUserId), isDark);
    } else {
      saved = await prefs.setBool(_themeKeyPrefix, isDark);
    }
    debugPrint('THEME SAVED: $isDark (userId=$resolvedUserId) -> $saved');

    if (!syncWithServer) {
      return saved;
    }

    if (!_isValidUserId(resolvedUserId)) {
      debugPrint('THEME SYNC SKIPPED: no valid active userId');
      return false;
    }

    try {
      final uri = Uri.parse('$_baseUrl/api/users/me/theme');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (bearerToken != null && bearerToken.isNotEmpty)
          'Authorization': 'Bearer $bearerToken',
      };

      final response = await http
          .put(
            uri,
            headers: headers,
            body: jsonEncode({'userId': resolvedUserId, 'isDarkMode': isDark}),
          )
          .timeout(_requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('THEME SYNCED TO API: $isDark (userId=$resolvedUserId)');
        return true;
      }

      debugPrint('THEME SYNC FAILED: ${response.statusCode} ${response.body}');
      return false;
    } on TimeoutException {
      debugPrint('THEME SYNC TIMEOUT: $_baseUrl/api/users/me/theme');
      return false;
    } catch (e) {
      debugPrint('THEME SYNC ERROR: $e');
      return false;
    }
  }

  static Future<void> clearActiveUser({bool resetToLight = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeUserIdKey);
    if (resetToLight) {
      themeMode.value = ThemeMode.light;
    }
  }
}
