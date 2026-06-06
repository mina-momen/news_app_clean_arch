// lib/presentation/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/category.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/widgets.dart';
import 'search_screen.dart';
import 'screens.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      _HomeTab(onTabChange: _onTabChange),
      const SearchScreen(),
      const CategoriesScreen(),
      const SettingsScreen(),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().loadArticles();
    });
  }

  void _onTabChange(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabChange,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.category_outlined), activeIcon: Icon(Icons.category), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final ValueChanged<int> onTabChange;
  const _HomeTab({required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text('News App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => onTabChange(1),
          ),
        ],
      ),
      drawer: _AppDrawer(onTabChange: onTabChange),
      body: Consumer<HomeViewModel>(
        builder: (context, vm, _) {
          return Column(
            children: [
              // Category chips
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: NewsCategory.all.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = NewsCategory.all[i];
                    return CategoryChip(
                      label: cat.label,
                      isSelected: vm.selectedCategory == cat,
                      onTap: () => vm.selectCategory(cat),
                    );
                  },
                ),
              ),
              Expanded(child: _buildBody(context, vm)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, HomeViewModel vm) {
    return switch (vm.state) {
      ViewState.initial || ViewState.loading when vm.articles.isEmpty =>
        const Center(child: CircularProgressIndicator()),
      ViewState.error when vm.articles.isEmpty =>
        AppErrorWidget(message: vm.errorMessage, onRetry: () => vm.loadArticles(refresh: true)),
      _ => RefreshIndicator(
          onRefresh: () => vm.loadArticles(refresh: true),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                vm.loadMore();
              }
              return false;
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 16),
              itemCount: vm.articles.length + (vm.isLoadingMore ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == vm.articles.length) {
                  return const Center(child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ));
                }
                return ArticleCard(article: vm.articles[i]);
              },
            ),
          ),
        ),
    };
  }
}

class _AppDrawer extends StatelessWidget {
  final ValueChanged<int> onTabChange;
  const _AppDrawer({required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF2E7D32)),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white24,
                  radius: 28,
                  child: Icon(Icons.newspaper, color: Colors.white, size: 30),
                ),
                SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('News App', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
                    Text('v1.0.0', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          _DrawerItem(
            icon: Icons.home,
            label: 'Home',
            onTap: () {
              Navigator.pop(context);
              onTabChange(0);
            },
          ),
          _DrawerItem(
            icon: Icons.category,
            label: 'Categories',
            onTap: () {
              Navigator.pop(context);
              onTabChange(2);
            },
          ),
          _DrawerItem(
            icon: Icons.search,
            label: 'Search',
            onTap: () {
              Navigator.pop(context);
              onTabChange(1);
            },
          ),
          _DrawerItem(icon: Icons.bookmark_outline, label: 'Saved Articles', onTap: () => Navigator.pop(context)),
          const Divider(),
          _DrawerItem(
            icon: Icons.settings,
            label: 'Settings',
            onTap: () {
              Navigator.pop(context);
              onTabChange(3);
            },
          ),
          _DrawerItem(icon: Icons.info_outline, label: 'About', onTap: () => Navigator.pop(context)),
          _DrawerItem(icon: Icons.star_outline, label: 'Rate App', onTap: () => Navigator.pop(context)),
          _DrawerItem(icon: Icons.share, label: 'Share App', onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _DrawerItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(label),
      onTap: onTap,
    );
  }
}
