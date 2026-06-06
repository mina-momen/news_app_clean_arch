// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'lib/core/di/injection_container.dart';
import 'lib/presentation/screens/home_screen.dart';
import 'lib/presentation/screens/screens.dart';
import 'lib/presentation/theme/app_theme.dart';
import 'lib/presentation/viewmodels/home_viewmodel.dart';
import 'lib/presentation/viewmodels/search_viewmodel.dart';
import 'lib/presentation/viewmodels/settings_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const NewsApp());
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sl<HomeViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<SearchViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<SettingsViewModel>()),
      ],
      child: Consumer<SettingsViewModel>(
        builder: (_, settings, __) => MaterialApp(
          title: 'News App',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          initialRoute: '/',
          routes: {
            '/': (_) => const SplashScreen(),
            '/home': (_) => const HomeScreen(),
          },
        ),
      ),
    );
  }
}
