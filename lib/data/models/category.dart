class Category {
  final String id;
  final String name;
  final String thumbnail;
  final String description;

  const Category({
    required this.id,
    required this.name,
    this.thumbnail = '',
    this.description = '',
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id']?.toString() ?? '',
      name: json['category'] as String? ?? '',
      thumbnail: (json['categoryThumb'] ?? json['category_thumb']) as String? ?? '',
      description: (json['categoryDescription'] ?? json['category_description']) as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': name,
      'category_thumb': thumbnail,
      'category_description': description,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
