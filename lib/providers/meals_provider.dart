import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/models.dart';
import 'repository_provider.dart';

/// Provider for all meals
final mealsProvider = FutureProvider<List<Meal>>((ref) async {
  final repository = ref.watch(mealRepositoryProvider);
  return repository.getMeals();
});

/// Provider for popular meals
final popularMealsProvider = FutureProvider<List<Meal>>((ref) async {
  final repository = ref.watch(mealRepositoryProvider);
  return repository.getPopularMeals(limit: 10);
});

/// Provider for a random meal
final randomMealProvider = FutureProvider<Meal?>((ref) async {
  final repository = ref.watch(mealRepositoryProvider);
  return repository.getRandomMeal();
});

/// Provider for a single meal by ID
final mealByIdProvider = FutureProvider.family<Meal, String>((ref, id) async {
  final repository = ref.watch(mealRepositoryProvider);
  return repository.getMealById(id);
});

/// Provider for meals filtered by category
final mealsByCategoryProvider = FutureProvider.family<List<Meal>, String>((
  ref,
  category,
) async {
  final repository = ref.watch(mealRepositoryProvider);
  if (category.isEmpty || category == 'All') {
    return repository.getMeals();
  }
  return repository.getMealsByCategory(category);
});
