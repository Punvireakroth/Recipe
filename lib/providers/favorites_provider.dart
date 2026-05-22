import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/favorites_storage.dart';
import '../data/models/models.dart';

/// Provider for the favorites storage
final favoritesStorageProvider = Provider<FavoritesStorage>((ref) {
  return FavoritesStorage();
});

/// Notifier for managing favorites state
class FavoritesNotifier extends StateNotifier<List<Meal>> {
  final FavoritesStorage _storage;

  FavoritesNotifier(this._storage) : super([]) {
    _loadFavorites();
  }

  void _loadFavorites() {
    state = _storage.getAllFavorites();
  }

  /// Check if a meal is in favorites
  bool isFavorite(String mealId) {
    return state.any((meal) => meal.id == mealId);
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(Meal meal) async {
    await _storage.toggleFavorite(meal);
    _loadFavorites();
  }

  /// Add to favorites
  Future<void> addFavorite(Meal meal) async {
    await _storage.addFavorite(meal);
    _loadFavorites();
  }

  /// Remove from favorites
  Future<void> removeFavorite(String mealId) async {
    await _storage.removeFavorite(mealId);
    _loadFavorites();
  }

  /// Clear all favorites
  Future<void> clearAll() async {
    await _storage.clearAll();
    _loadFavorites();
  }
}

/// Provider for favorites state
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<Meal>>((
  ref,
) {
  final storage = ref.watch(favoritesStorageProvider);
  return FavoritesNotifier(storage);
});

/// Provider to check if a specific meal is favorite
final isFavoriteProvider = Provider.family<bool, String>((ref, mealId) {
  final favorites = ref.watch(favoritesProvider);
  return favorites.any((meal) => meal.id == mealId);
});
