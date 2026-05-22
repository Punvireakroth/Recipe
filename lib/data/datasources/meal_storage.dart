import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/models.dart';

class MealStorage {
  static const String _mealsBoxName = AppConstants.mealsBox;

  // Box for persisted meals (both local-only and updated remote meals)
  Box<Map>? _mealsBox;

  // Box for deleted meal ids (tombstones so API results can be filtered)
  static const String _deletedBoxName = '${AppConstants.mealsBox}_deleted';
  Box<bool>? _deletedBox;

  Future<void> init() async {
    _mealsBox = await Hive.openBox<Map>(_mealsBoxName);
    _deletedBox = await Hive.openBox<bool>(_deletedBoxName);
  }

  Box<Map> get _meals {
    if (_mealsBox == null || !_mealsBox!.isOpen) {
      throw Exception('MealStorage not initialized. Call init() first.');
    }
    return _mealsBox!;
  }

  Box<bool> get _deleted {
    if (_deletedBox == null || !_deletedBox!.isOpen) {
      throw Exception('MealStorage not initialized. Call init() first.');
    }
    return _deletedBox!;
  }

  /// Return all locally persisted meals (local-only and updated remote)
  List<Meal> getAllMeals() {
    return _meals.values
        .map((json) => Meal.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  /// Return meals that exist only locally (their id starts with "local_")
  List<Meal> getLocallyAddedMeals() {
    return getAllMeals().where((meal) => _isLocalId(meal.id)).toList();
  }

  /// Return meals that correspond to remote ids but have been updated locally.
  List<Meal> getUpdatedMeals() {
    return getAllMeals().where((meal) => !_isLocalId(meal.id)).toList();
  }

  /// Get a single meal by id from local storage.
  Meal? getById(String id) {
    final json = _meals.get(id);
    if (json == null) return null;
    return Meal.fromJson(Map<String, dynamic>.from(json));
  }

  /// Upsert a meal into local storage.
  Future<void> upsert(Meal meal) async {
    await _meals.put(meal.id, meal.toJson());
    await _deleted.delete(meal.id);
  }

  /// Remove a meal and add a tombstone so remote results can be filtered.
  Future<void> markDeleted(String id) async {
    await _meals.delete(id);
    await _deleted.put(id, true);
  }

  /// Clear deleted tombstone for a given id (used if a meal is recreated).
  Future<void> clearDeleted(String id) async {
    await _deleted.delete(id);
  }

  /// IDs that have been marked deleted locally.
  Set<String> getDeletedIds() {
    return _deleted.keys.map((key) => key.toString()).toSet();
  }

  bool isDeleted(String id) => _deleted.containsKey(id);

  bool _isLocalId(String id) => id.startsWith('local_');
}

