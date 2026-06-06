// lib/domain/entities/article.dart
import 'package:equatable/equatable.dart';

class Article extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String? content;
  final String? urlToImage;
  final String url;
  final String? author;
  final String sourceName;
  final DateTime publishedAt;
  final String category;

  const Article({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.urlToImage,
    required this.url,
    this.author,
    required this.sourceName,
    required this.publishedAt,
    required this.category,
  });

  @override
  List<Object?> get props => [id, title, url];
}
