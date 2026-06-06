// lib/core/utils/constants.dart

class AppConstants {
  // API
  static const String baseUrl = 'https://newsapi.org/v2';
  static const String apiKey = 'YOUR_NEWS_API_KEY'; // Replace with real key
  static const int pageSize = 20;

  // Cache keys
  static const String cachedArticlesKey = 'CACHED_ARTICLES';
  static const String selectedCategoryKey = 'SELECTED_CATEGORY';
  static const String darkModeKey = 'DARK_MODE';
  static const String languageKey = 'LANGUAGE';
}

class AppColors {
  static const int primary = 0xFF2E7D32;
  static const int primaryLight = 0xFF4CAF50;
  static const int primaryDark = 0xFF1B5E20;
  static const int accent = 0xFF66BB6A;

  static const Map<String, int> categoryColors = {
    'sports':      0xFF1565C0,
    'politics':    0xFF6A1B9A,
    'health':      0xFFC2185B,
    'business':    0xFFE65100,
    'environment': 0xFF2E7D32,
    'technology':  0xFF00838F,
    'science':     0xFF283593,
  };
}
