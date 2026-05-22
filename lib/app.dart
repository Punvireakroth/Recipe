import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'presentation/navigation/main_navigation.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'providers/onboarding_provider.dart';

class RecipeApp extends ConsumerStatefulWidget {
  const RecipeApp({super.key});

  @override
  ConsumerState<RecipeApp> createState() => _RecipeAppState();
}

class _RecipeAppState extends ConsumerState<RecipeApp> {
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    // Small delay to ensure the provider is ready
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      final isCompleted = ref.read(onboardingNotifierProvider);
      setState(() {
        _showOnboarding = !isCompleted;
      });
    }
  }

  void _onOnboardingComplete() {
    setState(() {
      _showOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Listen to onboarding state changes
    ref.listen(onboardingNotifierProvider, (previous, next) {
      if (next && _showOnboarding) {
        setState(() {
          _showOnboarding = false;
        });
      }
    });

    return MaterialApp(
      title: 'Recipe Finder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: _showOnboarding
          ? OnboardingScreen(onComplete: _onOnboardingComplete)
          : const MainNavigation(),
    );
  }
}
