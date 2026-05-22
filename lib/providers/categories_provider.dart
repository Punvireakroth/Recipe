import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/models.dart';
import 'repository_provider.dart';

/// Provider for all categories
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(mealRepositoryProvider);
  return repository.getCategories();
});

/// Provider for the selected category in Explore screen
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');
