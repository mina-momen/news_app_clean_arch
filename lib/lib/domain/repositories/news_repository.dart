// lib/domain/repositories/news_repository.dart
import '../entities/article.dart';
import '../../core/utils/result.dart';

abstract interface class NewsRepository {
  Future<Result<List<Article>>> getTopHeadlines({
    String category = 'general',
    int page = 1,
  });

  Future<Result<List<Article>>> searchArticles({
    required String query,
    int page = 1,
  });

  Future<Result<List<Article>>> getArticlesByCategory(String category);
}
