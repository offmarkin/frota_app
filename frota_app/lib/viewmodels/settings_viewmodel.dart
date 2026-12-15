import 'package:flutter/material.dart';

import '../data/repositories/settings_repository.dart';
import '../data/services/api_client.dart';

/// Preferências do app (persistidas com shared_preferences).
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._repo);
  final SettingsRepository _repo;

  String _baseUrl = SettingsRepository.urlPadrao;
  String get baseUrl => _baseUrl;

  bool _isDark = false;
  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  /// Chamado no main() antes do runApp.
  Future<void> carregar() async {
    _baseUrl = await _repo.getBaseUrl();
    _isDark = await _repo.getThemeMode();
    notifyListeners();
  }

  Future<void> alterarTema(bool isDark) async {
    _isDark = isDark;
    notifyListeners();
    await _repo.saveThemeMode(isDark);
  }

  Future<void> salvarBaseUrl(String url) async {
    _baseUrl = url.trim();
    notifyListeners();
    await _repo.saveBaseUrl(_baseUrl);
  }

  /// Testa uma URL chamando GET /dashboard/resumo. Devolve null se deu certo.
  Future<String?> testarConexao(String url) async {
    final api = ApiClient(baseUrl: () => url);
    try {
      await api.get('/dashboard/resumo');
      return null;
    } on ApiException catch (e) {
      return e.descricao;
    }
  }
}
