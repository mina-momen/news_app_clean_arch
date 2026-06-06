// lib/presentation/viewmodels/search_viewmodel.dart
import 'package:flutter/foundation.dart';
import 'dart:async';
import '../../domain/entities/article.dart';
import '../../domain/usecases/news_usecases.dart';
import '../../core/utils/result.dart';

enum SearchState { idle, loading, loaded, empty, error }

class SearchViewModel extends ChangeNotifier {
  final SearchArticlesUseCase _searchUseCase;

  SearchViewModel(this._searchUseCase);

  SearchState _state = SearchState.idle;
  List<Article> _results = [];
  String _query = '';
  String _errorMessage = '';
  Timer? _debounceTimer;

  // Getters
  SearchState get state => _state;
  List<Article> get results => _results;
  String get query => _query;
  String get errorMessage => _errorMessage;

  void onQueryChanged(String query) {
    _query = query;
    _debounceTimer?.cancel();

    if (query.trim().isEmpty) {
      _state = SearchState.idle;
      _results = [];
      notifyListeners();
      return;
    }

    _state = SearchState.loading;
    notifyListeners();

    // Debounce 500ms — don't hit API on every keystroke
    _debounceTimer = Timer(const Duration(milliseconds: 500), () => _search(query));
  }

  Future<void> _search(String query) async {
    final result = await _searchUseCase.execute(query: query);

    result.when(
      success: (data) {
        _results = data;
        _state = data.isEmpty ? SearchState.empty : SearchState.loaded;
      },
      failure: (msg) {
        _errorMessage = msg;
        _state = SearchState.error;
      },
    );
    notifyListeners();
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    _query = '';
    _results = [];
    _state = SearchState.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
