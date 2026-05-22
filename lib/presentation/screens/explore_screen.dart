import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/providers.dart';
import '../widgets/widgets.dart';

enum ExploreSortOption { nameAsc, nameDesc }

class ExploreScreen extends ConsumerStatefulWidget {
  final Function(String) onMealTap;
  final Function(String) onMealLongPress;

  const ExploreScreen({
    super.key,
    required this.onMealTap,
    required this.onMealLongPress,
  });

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  ExploreSortOption? _currentSort;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showSortDialog() async {
    final result = await showDialog<ExploreSortOption>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Sort meals'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, ExploreSortOption.nameAsc),
            child: Row(
              children: [
                Icon(
                  _currentSort == ExploreSortOption.nameAsc
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                const Text('Name (A–Z)'),
              ],
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, ExploreSortOption.nameDesc),
            child: Row(
              children: [
                Icon(
                  _currentSort == ExploreSortOption.nameDesc
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                const Text('Name (Z–A)'),
              ],
            ),
          ),
        ],
      ),
    );
    if (result != null) {
      setState(() => _currentSort = result);
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.shimmerBase,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'Quick Filters',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Filter options will be available in a future update.',
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final mealsAsync = ref.watch(mealsByCategoryProvider(selectedCategory));

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            ref.invalidate(mealsByCategoryProvider(selectedCategory));
          },
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Explore',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  'Discover meals by category',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Sort',
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _currentSort != null
                                    ? AppColors.primary.withValues(alpha: 0.1)
                                    : AppColors.surfaceVariant,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                              child: Icon(
                                Icons.sort_rounded,
                                color: _currentSort != null
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                size: 20,
                              ),
                            ),
                            onPressed: _showSortDialog,
                          ),
                          IconButton(
                            tooltip: 'Filters',
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                              child: const Icon(
                                Icons.tune_rounded,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                            ),
                            onPressed: _showFilterBottomSheet,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Search bar
                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value.trim()),
                        decoration: InputDecoration(
                          hintText: 'Search meals...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.textTertiary,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded,
                                      color: AppColors.textTertiary),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

              // Category chips
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: categoriesAsync.when(
                    data: (categories) => ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      itemCount: categories.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding:
                                const EdgeInsets.only(right: AppSpacing.sm),
                            child: CategoryChip(
                              label: 'All',
                              isSelected: selectedCategory == 'All',
                              onTap: () {
                                ref
                                    .read(selectedCategoryProvider.notifier)
                                    .state = 'All';
                              },
                            ),
                          );
                        }
                        final category = categories[index - 1];
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: CategoryChip(
                            label: category.name,
                            isSelected: selectedCategory == category.name,
                            onTap: () {
                              ref
                                  .read(selectedCategoryProvider.notifier)
                                  .state = category.name;
                            },
                          ),
                        );
                      },
                    ),
                    loading: () => ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      itemCount: 5,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: const CategoryChipShimmer(),
                      ),
                    ),
                    error: (error, stack) => Center(
                      child: Text('Failed to load categories: $error'),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

              // Meal grid
              mealsAsync.when(
                data: (meals) {
                  var filteredMeals = meals.where((m) {
                    if (_searchQuery.isEmpty) return true;
                    return m.name
                        .toLowerCase()
                        .contains(_searchQuery.toLowerCase());
                  }).toList();

                  if (_currentSort == ExploreSortOption.nameAsc) {
                    filteredMeals.sort((a, b) =>
                        a.name.toLowerCase().compareTo(b.name.toLowerCase()));
                  } else if (_currentSort == ExploreSortOption.nameDesc) {
                    filteredMeals.sort((a, b) =>
                        b.name.toLowerCase().compareTo(a.name.toLowerCase()));
                  }

                  if (filteredMeals.isEmpty) {
                    return SliverFillRemaining(
                      child: EmptyStateView(
                        message: _searchQuery.isNotEmpty
                            ? 'No meals match "$_searchQuery"'
                            : 'No meals found in this category',
                        icon: Icons.restaurant_rounded,
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: AppSpacing.md,
                        mainAxisSpacing: AppSpacing.md,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final meal = filteredMeals[index];
                          return MealCard(
                            meal: meal,
                            width: double.infinity,
                            height: double.infinity,
                            onTap: () => widget.onMealTap(meal.id),
                            onLongPress: () =>
                                widget.onMealLongPress(meal.id),
                          );
                        },
                        childCount: filteredMeals.length,
                      ),
                    ),
                  );
                },
                loading: () => SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.md,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => const MealCardShimmer(
                        width: double.infinity,
                        height: double.infinity,
                      ),
                      childCount: 6,
                    ),
                  ),
                ),
                error: (error, stack) => SliverFillRemaining(
                  child: ErrorView(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(
                      mealsByCategoryProvider(selectedCategory),
                    ),
                  ),
                ),
              ),

              // Bottom spacing for FAB
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }
}
