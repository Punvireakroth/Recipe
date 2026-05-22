import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/meal_storage.dart';
import '../data/repositories/meal_repository.dart';
import 'api_provider.dart';

/// Provider for the meal storage (overridden in main.dart with initialized instance)
final mealStorageProvider = Provider<MealStorage>((ref) {
  return MealStorage();
});

/// Provider for the meal repository
final mealRepositoryProvider = Provider<MealRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  final storage = ref.watch(mealStorageProvider);
  return MealRepository(apiService: apiService, mealStorage: storage);
});
