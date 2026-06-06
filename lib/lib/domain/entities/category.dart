// lib/domain/entities/category.dart
import 'package:equatable/equatable.dart';

class NewsCategory extends Equatable {
  final String id;
  final String label;
  final String iconName;
  final int color;
  final int bgColor;

  const NewsCategory({
    required this.id,
    required this.label,
    required this.iconName,
    required this.color,
    required this.bgColor,
  });

  static const List<NewsCategory> all = [
    NewsCategory(id: 'general',     label: 'All',          iconName: 'grid',       color: 0xFF2E7D32, bgColor: 0xFFE8F5E9),
    NewsCategory(id: 'sports',      label: 'Sports',       iconName: 'sports_soccer', color: 0xFF1565C0, bgColor: 0xFFE3F2FD),
    NewsCategory(id: 'politics',    label: 'Politics',     iconName: 'account_balance', color: 0xFF6A1B9A, bgColor: 0xFFF3E5F5),
    NewsCategory(id: 'health',      label: 'Health',       iconName: 'favorite',   color: 0xFFC2185B, bgColor: 0xFFFCE4EC),
    NewsCategory(id: 'business',    label: 'Business',     iconName: 'bar_chart',  color: 0xFFE65100, bgColor: 0xFFFFF3E0),
    NewsCategory(id: 'environment', label: 'Environment',  iconName: 'eco',        color: 0xFF2E7D32, bgColor: 0xFFE8F5E9),
    NewsCategory(id: 'technology',  label: 'Tech',         iconName: 'computer',   color: 0xFF00838F, bgColor: 0xFFE0F7FA),
  ];

  @override
  List<Object> get props => [id];
}
