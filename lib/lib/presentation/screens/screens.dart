import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/category.dart';
import '../../core/utils/constants.dart';
import '../viewmodels/home_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';

// ArticleScreen
class ArticleScreen extends StatelessWidget {
  final Article article;
  const ArticleScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final catColor = Color(AppColors.categoryColors[article.category] ?? AppColors.primary);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: catColor,
        title: const Text('Article'),
        actions: [
          IconButton(icon: const Icon(Icons.bookmark_outline), onPressed: () {}),
          IconButton(icon: const Icon(Icons.share), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.urlToImage != null)
              CachedNetworkImage(
                imageUrl: article.urlToImage!,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(height: 220, color: catColor.withValues(alpha: 0.1)),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.category.toUpperCase(),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: catColor, letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  Text(article.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.3)),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Icon(Icons.access_time, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(DateFormat('MMM d, yyyy').format(article.publishedAt),
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(width: 12),
                    const Icon(Icons.source, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(article.sourceName, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ]),
                  if (article.author != null) ...[
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(article.author!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ]),
                  ],
                  const Divider(height: 24),
                  if (article.description != null) ...[
                    Text(article.description!, style: const TextStyle(fontSize: 16, height: 1.6)),
                    const SizedBox(height: 12),
                  ],
                  if (article.content != null)
                    Text(
                      article.content!.replaceAll(RegExp(r'\[\+\d+ chars\]'), ''),
                      style: const TextStyle(fontSize: 15, height: 1.7),
                    ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // In a real app, use url_launcher to open article.url
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Opening ${article.url}')),
                        );
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Read Full Article'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: catColor, foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CategoriesScreen
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = NewsCategory.all.where((c) => c.id != 'general').toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Pick your category')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text('Pick your category of interest', style: TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.3,
              ),
              itemCount: categories.length,
              itemBuilder: (_, i) {
                final cat = categories[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    context.read<HomeViewModel>().selectCategory(cat);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color(cat.bgColor),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_getCategoryIcon(cat.id), size: 36, color: Color(cat.color)),
                        const SizedBox(height: 8),
                        Text(cat.label, style: TextStyle(fontWeight: FontWeight.w600, color: Color(cat.color))),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String id) => switch (id) {
    'sports'      => Icons.sports_soccer,
    'politics'    => Icons.account_balance,
    'health'      => Icons.favorite,
    'business'    => Icons.bar_chart,
    'environment' => Icons.eco,
    'technology'  => Icons.computer,
    _             => Icons.article,
  };
}

// SettingsScreen
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<SettingsViewModel>(
        builder: (context, vm, _) => ListView(
          children: [
            const _SectionHeader('General'),
            ListTile(
              leading: const Icon(Icons.language, color: Color(0xFF2E7D32)),
              title: const Text('Language'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Text(vm.language, style: const TextStyle(color: Colors.grey)), const Icon(Icons.chevron_right)],
              ),
              onTap: () => _showLanguageDialog(context, vm),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined, color: Color(0xFF2E7D32)),
              title: const Text('Notifications'),
              value: vm.notificationsEnabled,
              activeThumbColor: const Color(0xFF2E7D32),
              onChanged: (_) => vm.toggleNotifications(),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined, color: Color(0xFF2E7D32)),
              title: const Text('Dark Mode'),
              value: vm.isDarkMode,
              activeThumbColor: const Color(0xFF2E7D32),
              onChanged: (_) => vm.toggleDarkMode(),
            ),
            const _SectionHeader('Categories'),
            ...NewsCategory.all.where((c) => c.id != 'general').map((cat) =>
              SwitchListTile(
                secondary: Icon(_getCategoryIcon(cat.id), color: Color(cat.color)),
                title: Text(cat.label),
                value: vm.isCategoryEnabled(cat.id),
                activeThumbColor: const Color(0xFF2E7D32),
                onChanged: (_) => vm.toggleCategory(cat.id),
              ),
            ),
            const _SectionHeader('About'),
            const ListTile(
              leading: Icon(Icons.info_outline, color: Color(0xFF2E7D32)),
              title: Text('Version'),
              trailing: Text('1.0.0', style: TextStyle(color: Colors.grey)),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined, color: Color(0xFF2E7D32)),
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsViewModel vm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Arabic', 'French', 'Spanish'].map((lang) =>
            ListTile(
              title: Text(lang),
              trailing: vm.language == lang ? const Icon(Icons.check, color: Color(0xFF2E7D32)) : null,
              onTap: () { vm.setLanguage(lang); Navigator.pop(context); },
            )
          ).toList(),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String id) => switch (id) {
    'sports'      => Icons.sports_soccer,
    'politics'    => Icons.account_balance,
    'health'      => Icons.favorite,
    'business'    => Icons.bar_chart,
    'environment' => Icons.eco,
    'technology'  => Icons.computer,
    _             => Icons.article,
  };
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(title.toUpperCase(),
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey, letterSpacing: 0.5)),
  );
}

// SplashScreen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF2E7D32),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 44, backgroundColor: Colors.white,
              child: Icon(Icons.newspaper, size: 44, color: Color(0xFF2E7D32)),
            ),
            SizedBox(height: 20),
            Text('News App', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Stay informed, anytime', style: TextStyle(color: Colors.white70, fontSize: 14)),
            SizedBox(height: 48),
            CircularProgressIndicator(color: Colors.white54, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}
