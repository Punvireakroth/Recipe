import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/datasources/favorites_storage.dart';
import 'data/datasources/meal_storage.dart';
import 'providers/favorites_provider.dart';
import 'providers/repository_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  final favoritesStorage = FavoritesStorage();
  await favoritesStorage.init();
   // Meal storage relies on the same Hive initialization
  final mealStorage = MealStorage();
  await mealStorage.init();

  runApp(
    ProviderScope(
      overrides: [
        // Provide the initialized storage
        favoritesStorageProvider.overrideWithValue(favoritesStorage),
        mealStorageProvider.overrideWithValue(mealStorage),
      ],
      child: const RecipeApp(),
    ),
  );
}
