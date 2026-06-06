// lib/data/repositories/news_repository_impl.dart
import '../../domain/entities/article.dart';
import '../../domain/repositories/news_repository.dart';
import '../../core/utils/result.dart';
import '../datasources/news_remote_datasource.dart';
import '../datasources/news_local_datasource.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource _remote;
  final NewsLocalDataSource _local;

  NewsRepositoryImpl(this._remote, this._local);

  @override
  Future<Result<List<Article>>> getTopHeadlines({
    String category = 'general',
    int page = 1,
  }) async {
    try {
      final articles = await _remote.getTopHeadlines(category: category, page: page);
      if (page == 1) await _local.cacheArticles(category, articles);
      return Success(articles);
    } catch (e) {
      // Fallback to cache
      final cached = await _local.getCachedArticles(category);
      if (cached.isNotEmpty) return Success(cached);
      
      String message = 'Failed to load news. Check your internet connection.';
      if (e.toString().contains('401')) {
        message = 'Invalid API Key. Please check your NewsAPI key in constants.dart';
      } else if (e.toString().contains('429')) {
        message = 'API rate limit reached. Try again later.';
      }
      return Failure(message);
    }
  }

  @override
  Future<Result<List<Article>>> searchArticles({
    required String query,
    int page = 1,
  }) async {
    try {
      final articles = await _remote.searchArticles(query: query, page: page);
      return Success(articles);
    } catch (e) {
      return Failure('Search failed: ${e.toString()}');
    }
  }

  @override
  Future<Result<List<Article>>> getArticlesByCategory(String category) =>
      getTopHeadlines(category: category);
}
