// lib/core/di/injection_container.dart
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/news_remote_datasource.dart';
import '../../data/datasources/news_local_datasource.dart';
import '../../data/repositories/news_repository_impl.dart';
import '../../domain/repositories/news_repository.dart';
import '../../domain/usecases/news_usecases.dart';
import '../../presentation/viewmodels/home_viewmodel.dart';
import '../../presentation/viewmodels/search_viewmodel.dart';
import '../../presentation/viewmodels/settings_viewmodel.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  sl.registerLazySingleton(() => http.Client());
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  // DataSources
  sl.registerLazySingleton<NewsRemoteDataSource>(
    () => NewsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NewsLocalDataSource>(
    () => NewsLocalDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<NewsRepository>(
    () => NewsRepositoryImpl(sl(), sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetTopHeadlinesUseCase(sl()));
  sl.registerLazySingleton(() => SearchArticlesUseCase(sl()));
  sl.registerLazySingleton(() => GetArticlesByCategoryUseCase(sl()));

  // ViewModels
  sl.registerFactory(() => HomeViewModel(sl(), sl()));
  sl.registerFactory(() => SearchViewModel(sl()));
  sl.registerFactory(() => SettingsViewModel(sl()));
}
