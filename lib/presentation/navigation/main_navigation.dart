import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/categories_provider.dart';
import '../../providers/meals_provider.dart';
import '../../providers/repository_provider.dart';
import '../screens/add_edit_meal_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/meal_detail_screen.dart';
import '../widgets/app_drawer.dart';

/// Provider for the current navigation index
final navigationIndexProvider = StateProvider<int>((ref) => 0);

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<Widget> _screens = [];
  String? _selectedMealId;
  bool _showMealDetail = false;

  @override
  void initState() {
    super.initState();
    _initScreens();
  }

  void _initScreens() {
    _screens.addAll([
      HomeScreen(
        onMealTap: _navigateToMealDetail,
        onMealLongPress: _showMealOptions,
        onCategoryTap: _navigateToCategory,
        onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      ExploreScreen(
        onMealTap: _navigateToMealDetail,
        onMealLongPress: _showMealOptions,
      ),
      FavoritesScreen(
        onMealTap: _navigateToMealDetail,
        onMealLongPress: _showMealOptions,
      ),
    ]);
  }

  void _navigateToMealDetail(String mealId) {
    setState(() {
      _selectedMealId = mealId;
      _showMealDetail = true;
    });
  }

  void _navigateToCategory(String category) {
    ref.read(selectedCategoryProvider.notifier).state = category;
    ref.read(navigationIndexProvider.notifier).state = 1;
  }

  void _closeMealDetail() {
    setState(() {
      _showMealDetail = false;
      _selectedMealId = null;
    });
  }

  void _showMealOptions(String mealId) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.shimmerBase,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Meal Options',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 20),
                ),
                title: const Text('Edit Meal'),
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateToEditMeal(mealId);
                },
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                ),
                title: Text('Delete Meal', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDeleteMeal(mealId);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToAddMeal() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditMealScreen(onSaved: _refreshMeals),
      ),
    );
  }

  void _navigateToEditMeal(String mealId) async {
    try {
      final meal = await ref.read(mealByIdProvider(mealId).future);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AddEditMealScreen(
            meal: meal,
            onSaved: () {
              _refreshMeals();
              ref.invalidate(mealByIdProvider(mealId));
            },
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load meal: $e')),
        );
      }
    }
  }

  void _confirmDeleteMeal(String mealId) {
    final platform = Theme.of(context).platform;

    Future<void> performDelete(BuildContext dialogContext) async {
      Navigator.pop(dialogContext);
      try {
        await ref.read(mealRepositoryProvider).deleteMeal(mealId);
        _refreshMeals();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Meal deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete: $e')),
          );
        }
      }
    }

    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Delete Meal?'),
          content: const Text(
            'This will permanently remove the meal. This action cannot be undone.',
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () => performDelete(ctx),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete Meal?'),
          content: const Text(
            'This will permanently remove the meal. This action cannot be undone.',
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => performDelete(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
    }
  }

  void _refreshMeals() {
    ref.invalidate(mealsProvider);
    ref.invalidate(popularMealsProvider);
    ref.invalidate(randomMealProvider);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(navigationIndexProvider);

    if (_showMealDetail && _selectedMealId != null) {
      return MealDetailScreen(
        mealId: _selectedMealId!,
        onBack: _closeMealDetail,
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      drawer: AppDrawer(
        currentIndex: currentIndex,
        onNavigate: (index) {
          ref.read(navigationIndexProvider.notifier).state = index;
        },
        onAddMeal: _navigateToAddMeal,
      ),
      body: IndexedStack(index: currentIndex, children: _screens),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddMeal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Meal'),
        tooltip: 'Add new meal',
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          ref.read(navigationIndexProvider.notifier).state = index;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
