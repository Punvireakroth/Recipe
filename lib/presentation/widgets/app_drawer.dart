import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class AppDrawer extends StatelessWidget {
  final int currentIndex;
  final Function(int) onNavigate;
  final VoidCallback onAddMeal;

  const AppDrawer({
    super.key,
    required this.currentIndex,
    required this.onNavigate,
    required this.onAddMeal,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Gradient header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd - 1.5),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.restaurant_menu_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recipe Finder',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Discover & Cook',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.8),
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Navigation items
          _DrawerItem(
            icon: currentIndex == 0
                ? Icons.home_rounded
                : Icons.home_outlined,
            label: 'Home',
            selected: currentIndex == 0,
            onTap: () {
              Navigator.pop(context);
              onNavigate(0);
            },
          ),
          _DrawerItem(
            icon: currentIndex == 1
                ? Icons.explore_rounded
                : Icons.explore_outlined,
            label: 'Explore',
            selected: currentIndex == 1,
            onTap: () {
              Navigator.pop(context);
              onNavigate(1);
            },
          ),
          _DrawerItem(
            icon: currentIndex == 2
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            label: 'Favorites',
            selected: currentIndex == 2,
            onTap: () {
              Navigator.pop(context);
              onNavigate(2);
            },
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Divider(color: AppColors.shimmerBase),
          ),

          _DrawerItem(
            icon: Icons.add_circle_outline_rounded,
            label: 'Add New Meal',
            iconColor: AppColors.primary,
            onTap: () {
              Navigator.pop(context);
              onAddMeal();
            },
          ),

          const Spacer(),

          // About button
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: OutlinedButton.icon(
              onPressed: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Recipe Finder',
                  applicationVersion: '1.0.0',
                  applicationIcon: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 48,
                      height: 48,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.restaurant_menu_rounded,
                        size: 48,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  children: const [
                    Text(
                      'A Flutter recipe finder app with meal browsing, '
                      'favorites, and categories.',
                    ),
                  ],
                );
              },
              icon: const Icon(Icons.info_outline_rounded, size: 18),
              label: const Text('About App'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color? iconColor;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? (selected ? AppColors.primary : null);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      child: ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Icon(
            icon,
            color: color ?? AppColors.textSecondary,
            size: 22,
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: color,
            fontSize: 15,
          ),
        ),
        selected: selected,
        selectedTileColor: AppColors.primary.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        onTap: onTap,
      ),
    );
  }
}
