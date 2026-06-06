// lib/data/models/article_model.dart
import '../../domain/entities/article.dart';

class ArticleModel extends Article {
  const ArticleModel({
    required super.id,
    required super.title,
    super.description,
    super.content,
    super.urlToImage,
    required super.url,
    super.author,
    required super.sourceName,
    required super.publishedAt,
    required super.category,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json, {String category = 'general'}) {
    return ArticleModel(
      id: json['url'] ?? DateTime.now().toIso8601String(),
      title: json['title'] ?? 'No Title',
      description: json['description'],
      content: json['content'],
      urlToImage: json['urlToImage'],
      url: json['url'] ?? '',
      author: json['author'],
      sourceName: json['source']?['name'] ?? 'Unknown',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
      category: category,
    );
  }

  Map<String, dynamic> toJson() => {
    'url': url,
    'title': title,
    'description': description,
    'content': content,
    'urlToImage': urlToImage,
    'author': author,
    'source': {'name': sourceName},
    'publishedAt': publishedAt.toIso8601String(),
    'category': category,
  };

  factory ArticleModel.fromEntity(Article article) => ArticleModel(
    id: article.id,
    title: article.title,
    description: article.description,
    content: article.content,
    urlToImage: article.urlToImage,
    url: article.url,
    author: article.author,
    sourceName: article.sourceName,
    publishedAt: article.publishedAt,
    category: article.category,
  );
}
