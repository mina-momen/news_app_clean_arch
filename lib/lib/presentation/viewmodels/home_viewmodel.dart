// lib/presentation/viewmodels/home_viewmodel.dart
import 'package:flutter/cupertino.dart';

import '../../domain/entities/article.dart';
import '../../domain/entities/category.dart';
import '../../domain/usecases/news_usecases.dart';
import '../../core/utils/result.dart';

enum ViewState { initial, loading, loaded, error }

class HomeViewModel extends ChangeNotifier {
  final GetTopHeadlinesUseCase _getHeadlines;
  final GetArticlesByCategoryUseCase _getByCategory;

  HomeViewModel(this._getHeadlines, this._getByCategory);

  ViewState _state = ViewState.initial;
  List<Article> _articles = [];
  String _errorMessage = '';
  NewsCategory _selectedCategory = NewsCategory.all.first;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  // Getters
  ViewState get state => _state;
  List<Article> get articles => _articles;
  String get errorMessage => _errorMessage;
  NewsCategory get selectedCategory => _selectedCategory;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  Future<void> loadArticles({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _articles = [];
    }
    _state = ViewState.loading;
    notifyListeners();

    final result = await _getHeadlines.execute(
      category: _selectedCategory.id,
      page: _currentPage,
    );

    result.when(
      success: (data) {
        _articles = [..._articles, ...data];
        _hasMore = data.length >= 20;
        _state = ViewState.loaded;
      },
      failure: (msg) {
        _errorMessage = msg;
        _state = ViewState.error;
      },
    );
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    _currentPage++;
    notifyListeners();

    final result = await _getHeadlines.execute(
      category: _selectedCategory.id,
      page: _currentPage,
    );

    result.when(
      success: (data) {
        _articles = [..._articles, ...data];
        _hasMore = data.length >= 20;
      },
      failure: (_) => _currentPage--,
    );
    _isLoadingMore = false;
    notifyListeners();
  }

  void selectCategory(NewsCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    loadArticles(refresh: true);
  }
}
