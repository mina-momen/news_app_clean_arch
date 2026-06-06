// lib/data/datasources/news_local_datasource.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article_model.dart';
import '../../core/utils/constants.dart';

abstract interface class NewsLocalDataSource {
  Future<List<ArticleModel>> getCachedArticles(String category);
  Future<void> cacheArticles(String category, List<ArticleModel> articles);
  Future<String> getSelectedCategory();
  Future<void> saveSelectedCategory(String category);
  Future<bool> getDarkMode();
  Future<void> saveDarkMode(bool value);
}

class NewsLocalDataSourceImpl implements NewsLocalDataSource {
  final SharedPreferences _prefs;
  NewsLocalDataSourceImpl(this._prefs);

  @override
  Future<List<ArticleModel>> getCachedArticles(String category) async {
    final key = '${AppConstants.cachedArticlesKey}_$category';
    final json = _prefs.getString(key);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => ArticleModel.fromJson(e, category: category)).toList();
  }

  @override
  Future<void> cacheArticles(String category, List<ArticleModel> articles) async {
    final key = '${AppConstants.cachedArticlesKey}_$category';
    await _prefs.setString(key, jsonEncode(articles.map((a) => a.toJson()).toList()));
  }

  @override
  Future<String> getSelectedCategory() async =>
      _prefs.getString(AppConstants.selectedCategoryKey) ?? 'general';

  @override
  Future<void> saveSelectedCategory(String category) async =>
      _prefs.setString(AppConstants.selectedCategoryKey, category);

  @override
  Future<bool> getDarkMode() async =>
      _prefs.getBool(AppConstants.darkModeKey) ?? false;

  @override
  Future<void> saveDarkMode(bool value) async =>
      _prefs.setBool(AppConstants.darkModeKey, value);
}
