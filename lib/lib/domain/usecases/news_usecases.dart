// lib/domain/usecases/get_top_headlines_usecase.dart
import '../entities/article.dart';
import '../repositories/news_repository.dart';
import '../../core/utils/result.dart';

class GetTopHeadlinesUseCase {
  final NewsRepository _repository;
  GetTopHeadlinesUseCase(this._repository);

  Future<Result<List<Article>>> execute({
    String category = 'general',
    int page = 1,
  }) =>
      _repository.getTopHeadlines(category: category, page: page);
}

// lib/domain/usecases/search_articles_usecase.dart
class SearchArticlesUseCase {
  final NewsRepository _repository;
  SearchArticlesUseCase(this._repository);

  Future<Result<List<Article>>> execute({
    required String query,
    int page = 1,
  }) async {
    if (query.trim().isEmpty) {
      return const Success([]);
    }
    return _repository.searchArticles(query: query, page: page);
  }
}

// lib/domain/usecases/get_articles_by_category_usecase.dart
class GetArticlesByCategoryUseCase {
  final NewsRepository _repository;
  GetArticlesByCategoryUseCase(this._repository);

  Future<Result<List<Article>>> execute(String category) =>
      _repository.getArticlesByCategory(category);
}
