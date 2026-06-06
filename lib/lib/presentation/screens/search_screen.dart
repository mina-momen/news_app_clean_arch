// lib/presentation/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/search_viewmodel.dart';
import '../widgets/widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search News')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Consumer<SearchViewModel>(
              builder: (context, vm, _) => TextField(
                controller: _controller,
                autofocus: false,
                decoration: InputDecoration(
                  hintText: 'Search articles...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: vm.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            vm.clearSearch();
                          },
                        )
                      : null,
                ),
                onChanged: (q) => context.read<SearchViewModel>().onQueryChanged(q),
              ),
            ),
          ),
          // Results
          Expanded(
            child: Consumer<SearchViewModel>(
              builder: (context, vm, _) => switch (vm.state) {
                SearchState.idle => _SearchIdleView(),
                SearchState.loading => const Center(child: CircularProgressIndicator()),
                SearchState.empty => _EmptyResultsView(query: vm.query),
                SearchState.error => Center(child: Text(vm.errorMessage, style: const TextStyle(color: Colors.red))),
                SearchState.loaded => Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        alignment: Alignment.centerLeft,
                        color: Colors.grey[100],
                        child: Text(
                          '${vm.results.length} result${vm.results.length != 1 ? 's' : ''} for "${vm.query}"',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: vm.results.length,
                          itemBuilder: (_, i) => ArticleCard(article: vm.results[i]),
                        ),
                      ),
                    ],
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchIdleView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final suggestions = ['Football', 'Politics', 'Health', 'Business', 'Technology', 'Climate'];
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('Search for news', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          const Text('Type keywords to search all categories', style: TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 24),
          // Quick search chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: suggestions.map((s) => ActionChip(
              label: Text(s),
              backgroundColor: const Color(0xFFE8F5E9),
              labelStyle: const TextStyle(color: Color(0xFF2E7D32), fontSize: 13),
              onPressed: () => context.read<SearchViewModel>().onQueryChanged(s),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _EmptyResultsView extends StatelessWidget {
  final String query;
  const _EmptyResultsView({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No results for "$query"', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          const Text('Try different keywords', style: TextStyle(fontSize: 13, color: Colors.grey)),
        ],
      ),
    );
  }
}
