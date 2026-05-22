import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../models/models.dart';

class FavoritesStorage {
  static const String _boxName = AppConstants.favoritesBox;
  Box<Map>? _box;

  /// Initialize Hive and open the favorites box
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<Map>(_boxName);
  }

  /// Get the box instance
  Box<Map> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('FavoritesStorage not initialized. Call init() first.');
    }
    return _box!;
  }

  /// Add a meal to favorites
  Future<void> addFavorite(Meal meal) async {
    await box.put(meal.id, meal.toJson());
  }

  /// Remove a meal from favorites
  Future<void> removeFavorite(String mealId) async {
    await box.delete(mealId);
  }

  /// Check if a meal is in favorites
  bool isFavorite(String mealId) {
    return box.containsKey(mealId);
  }

  /// Get all favorite meals
  List<Meal> getAllFavorites() {
    return box.values
        .map((json) => Meal.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Toggle favorite status
  Future<bool> toggleFavorite(Meal meal) async {
    if (isFavorite(meal.id)) {
      await removeFavorite(meal.id);
      return false;
    } else {
      await addFavorite(meal);
      return true;
    }
  }

  /// Get count of favorites
  int get favoritesCount => box.length;

  /// Clear all favorites
  Future<void> clearAll() async {
    await box.clear();
  }

  /// Listen to changes in favorites
  Stream<BoxEvent> watchFavorites() {
    return box.watch();
  }
}
