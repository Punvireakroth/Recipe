import 'ingredient_item.dart';

class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String? tags;
  final String? youtube;
  final String? source;
  final List<IngredientItem> ingredients;

  const Meal({
    required this.id,
    required this.name,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.thumbnail = '',
    this.tags,
    this.youtube,
    this.source,
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredientsList = json['ingredients'] as List<dynamic>?;

    return Meal(
      id: json['id']?.toString() ?? '',
      name: json['meal'] as String? ?? '',
      category: json['category'] as String? ?? '',
      area: json['area'] as String? ?? '',
      instructions: json['instructions'] as String? ?? '',
      thumbnail: (json['mealThumb'] ?? json['meal_thumb']) as String? ?? '',
      tags: json['tags'] as String?,
      youtube: json['youtube'] as String?,
      source: (json['source'] ?? json['source_url']) as String?,
      ingredients: ingredientsList
              ?.map((e) {
                if (e is Map<String, dynamic>) {
                  return IngredientItem.fromJson(e);
                }
                if (e is Map) {
                  return IngredientItem.fromJson(
                    Map<String, dynamic>.from(e),
                  );
                }
                throw ArgumentError(
                  'Invalid ingredient item type: ${e.runtimeType}',
                );
              })
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'meal': name,
      'category': category,
      'area': area,
      'instructions': instructions,
      'meal_thumb': thumbnail,
      'tags': tags,
      'youtube': youtube,
      'source_url': source,
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
    };
  }

  /// Get list of tags as a List
  List<String> get tagsList =>
      tags
          ?.split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList() ??
      [];

  /// Create a copy with modifications
  Meal copyWith({
    String? id,
    String? name,
    String? category,
    String? area,
    String? instructions,
    String? thumbnail,
    String? tags,
    String? youtube,
    String? source,
    List<IngredientItem>? ingredients,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      area: area ?? this.area,
      instructions: instructions ?? this.instructions,
      thumbnail: thumbnail ?? this.thumbnail,
      tags: tags ?? this.tags,
      youtube: youtube ?? this.youtube,
      source: source ?? this.source,
      ingredients: ingredients ?? this.ingredients,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Meal && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Meal(id: $id, name: $name)';
}
