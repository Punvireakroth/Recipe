import '../datasources/api_service.dart';
import '../datasources/meal_storage.dart';
import '../models/models.dart';

class MealRepository {
  final ApiService _apiService;
  final MealStorage _mealStorage;

  MealRepository({
    required ApiService apiService,
    required MealStorage mealStorage,
  })  : _apiService = apiService,
        _mealStorage = mealStorage;

  /// Fetch all meals from API, merged with local changes
  Future<List<Meal>> getMeals() async {
    List<Meal> remote = [];
    try {
      remote = await _apiService.getMeals();
    } catch (_) {
      // Fallback to local-only data when API is unavailable
    }
    return _mergeWithLocal(remote);
  }

  /// Fetch a single meal by ID (checks local first)
  Future<Meal> getMealById(String id) async {
    // Prefer local storage (updated or local-only) if available and not deleted
    final local = _mealStorage.getById(id);
    if (local != null && !_mealStorage.isDeleted(id)) {
      return local;
    }

    try {
      final remote = await _apiService.getMealById(id);
      final deletedIds = _mealStorage.getDeletedIds();
      if (deletedIds.contains(remote.id)) {
        throw Exception('Meal not found');
      }

      // If there is a locally updated version, prefer it
      final updated = _mealStorage.getById(remote.id);
      return updated ?? remote;
    } catch (_) {
      if (local != null) return local;
      rethrow;
    }
  }

  /// Fetch all categories
  Future<List<Category>> getCategories() async {
    return _apiService.getCategories();
  }

  /// Fetch meals filtered by category, merged with local changes
  Future<List<Meal>> getMealsByCategory(String category) async {
    final meals = await getMeals();
    if (category.isEmpty || category == 'All') return meals;
    return meals
        .where(
          (m) => m.category.toLowerCase() == category.toLowerCase(),
        )
        .toList();
  }

  /// Create a new meal via API; falls back to local storage on failure
  Future<Meal> createMeal(Map<String, dynamic> mealData) async {
    try {
      final created = await _apiService.createMeal(mealData);
      await _mealStorage.upsert(created);
      return created;
    } catch (_) {
      final meal = Meal(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        name: mealData['meal'] as String? ?? '',
        category: mealData['category'] as String? ?? '',
        area: mealData['area'] as String? ?? '',
        instructions: mealData['instructions'] as String? ?? '',
        thumbnail: (mealData['meal_thumb'] ?? mealData['mealThumb']) as String? ?? '',
      );
      await _mealStorage.upsert(meal);
      return meal;
    }
  }

  /// Update an existing meal via API; falls back to local storage on failure
  Future<Meal> updateMeal(String id, Map<String, dynamic> mealData) async {
    try {
      final updated = await _apiService.updateMeal(id, mealData);
      await _mealStorage.upsert(updated);
      return updated;
    } catch (_) {
      final meal = Meal(
        id: id,
        name: mealData['meal'] as String? ?? '',
        category: mealData['category'] as String? ?? '',
        area: mealData['area'] as String? ?? '',
        instructions: mealData['instructions'] as String? ?? '',
        thumbnail: (mealData['meal_thumb'] ?? mealData['mealThumb']) as String? ?? '',
      );
      await _mealStorage.upsert(meal);
      return meal;
    }
  }

  /// Delete a meal via API; falls back to local storage on failure
  Future<void> deleteMeal(String id) async {
    try {
      await _apiService.deleteMeal(id);
    } catch (_) {
      // Ignore API failures and rely on local deletion
    }
    await _mealStorage.markDeleted(id);
  }

  /// Get a random meal from the list
  Future<Meal?> getRandomMeal() async {
    final meals = await getMeals();
    if (meals.isEmpty) return null;
    meals.shuffle();
    return meals.first;
  }

  /// Get popular meals (first N)
  Future<List<Meal>> getPopularMeals({int limit = 10}) async {
    final meals = await getMeals();
    return meals.take(limit).toList();
  }

  List<Meal> _mergeWithLocal(List<Meal> remote) {
    final deletedIds = _mealStorage.getDeletedIds();
    final localMeals = _mealStorage.getAllMeals();

    // Start with remote meals, excluding those deleted locally
    final Map<String, Meal> byId = {
      for (final meal in remote)
        if (!deletedIds.contains(meal.id)) meal.id: meal,
    };

    // Apply local overrides and local-only meals
    for (final local in localMeals) {
      if (!deletedIds.contains(local.id)) {
        byId[local.id] = local;
      }
    }

    return byId.values.toList();
  }
}
