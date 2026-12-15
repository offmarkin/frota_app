import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistência local (shared_preferences) das preferências do usuário:
/// URL da API e tema claro/escuro.
class SettingsRepository {
  static const _urlKey = 'apiBaseUrl';
  static const _temaKey = 'isDarkMode';

  /// No emulador Android, "localhost" é o próprio emulador; o PC fica em 10.0.2.2.
  static String get urlPadrao {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api/v1';
    }
    return 'http://localhost:8080/api/v1';
  }

  Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_urlKey) ?? urlPadrao;
  }

  Future<void> saveBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_urlKey, url);
  }

  Future<bool> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_temaKey) ?? false;
  }

  Future<void> saveThemeMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_temaKey, isDark);
  }
}
