// lib/presentation/viewmodels/settings_viewmodel.dart
import 'package:flutter/foundation.dart';
import '../../data/datasources/news_local_datasource.dart';

class SettingsViewModel extends ChangeNotifier {
  final NewsLocalDataSource _local;

  SettingsViewModel(this._local) {
    _loadSettings();
  }

  bool _isDarkMode = false;
  String _language = 'English';
  bool _notificationsEnabled = true;
  Map<String, bool> _enabledCategories = {};

  bool get isDarkMode => _isDarkMode;
  String get language => _language;
  bool get notificationsEnabled => _notificationsEnabled;
  Map<String, bool> get enabledCategories => _enabledCategories;

  Future<void> _loadSettings() async {
    _isDarkMode = await _local.getDarkMode();
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _local.saveDarkMode(_isDarkMode);
    notifyListeners();
  }

  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    notifyListeners();
  }

  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
  }

  void toggleCategory(String categoryId) {
    _enabledCategories[categoryId] = !(_enabledCategories[categoryId] ?? true);
    notifyListeners();
  }

  bool isCategoryEnabled(String categoryId) =>
      _enabledCategories[categoryId] ?? true;
}
