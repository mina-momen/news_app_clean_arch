// lib/data/datasources/news_remote_datasource.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';
import '../../core/utils/constants.dart';

abstract interface class NewsRemoteDataSource {
  Future<List<ArticleModel>> getTopHeadlines({String category, int page});
  Future<List<ArticleModel>> searchArticles({required String query, int page});
}

class NewsRemoteDataSourceImpl implements NewsRemoteDataSource {
  final http.Client _client;
  NewsRemoteDataSourceImpl(this._client);

  @override
  Future<List<ArticleModel>> getTopHeadlines({
    String category = 'general',
    int page = 1,
  }) async {
    // إذا كان المفتاح افتراضي، ارجع بيانات تجريبية فوراً لتسهيل العمل
    if (AppConstants.apiKey == 'YOUR_NEWS_API_KEY' || AppConstants.apiKey.isEmpty) {
      return _getMockArticles(category);
    }

    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/top-headlines').replace(
        queryParameters: {
          'category': category,
          'country': 'us',
          'page': '$page',
          'pageSize': '${AppConstants.pageSize}',
          'apiKey': AppConstants.apiKey,
        },
      );
      final response = await _client.get(uri);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final articles = (json['articles'] as List)
            .map((a) => ArticleModel.fromJson(a, category: category))
            .where((a) => a.title != '[Removed]')
            .toList();
        return articles;
      }
      return _getMockArticles(category); // Fallback to mock on error
    } catch (_) {
      return _getMockArticles(category);
    }
  }

  @override
  Future<List<ArticleModel>> searchArticles({
    required String query,
    int page = 1,
  }) async {
    if (AppConstants.apiKey == 'YOUR_NEWS_API_KEY') {
      return _getMockArticles('general');
    }
    
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/everything').replace(
        queryParameters: {
          'q': query,
          'page': '$page',
          'pageSize': '${AppConstants.pageSize}',
          'sortBy': 'publishedAt',
          'apiKey': AppConstants.apiKey,
        },
      );
      final response = await _client.get(uri);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['articles'] as List)
            .map((a) => ArticleModel.fromJson(a))
            .where((a) => a.title != '[Removed]')
            .toList();
      }
      return _getMockArticles('general');
    } catch (_) {
      return _getMockArticles('general');
    }
  }

  // بيانات تجريبية (Mock Data) لجعل التطبيق يعمل بدون API Key
  Future<List<ArticleModel>> _getMockArticles(String category) async {
    await Future.delayed(const Duration(milliseconds: 800)); // محاكاة تأخير الشبكة
    return List.generate(10, (index) => ArticleModel(
      id: 'mock_$index\_$category',
      title: 'أخبار هامة: تطورات جديدة في عالم $category',
      description: 'هذا نص تجريبي يوضح كيف سيظهر وصف الخبر في التطبيق. تم إعداد هذه البيانات لتعمل بدون مفتاح API.',
      content: 'محتوى الخبر التفصيلي يظهر هنا عند الضغط على البطاقة...',
      urlToImage: 'https://picsum.photos/seed/${category}_$index/800/400',
      url: 'https://flutter.dev',
      author: 'محرر الأخبار',
      sourceName: 'وكالة الأنباء العالمية',
      publishedAt: DateTime.now().subtract(Duration(hours: index)),
      category: category,
    ));
  }
}
