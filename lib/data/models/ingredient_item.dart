class IngredientItem {
  final String ingredient;
  final String measure;

  const IngredientItem({required this.ingredient, required this.measure});

  factory IngredientItem.fromJson(Map<String, dynamic> json) {
    return IngredientItem(
      ingredient: json['ingredient'] as String? ?? '',
      measure: json['measure'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'ingredient': ingredient, 'measure': measure};
  }

  @override
  String toString() => '$measure $ingredient'.trim();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IngredientItem &&
          runtimeType == other.runtimeType &&
          ingredient == other.ingredient &&
          measure == other.measure;

  @override
  int get hashCode => ingredient.hashCode ^ measure.hashCode;
}
