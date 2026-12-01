import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/auth_service.dart';
import '../services/theme_controller.dart';
import '../widgets/badge_shelf.dart';
import 'badge_watcher.dart';
import '../utils/layout.dart';
import '../widgets/category_icon.dart';
import '../widgets/cookly_logo.dart';
import 'home_shell.dart';

/// Profile: account info, recipe stats, light/dark mode and sign out.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<User>();
    final recipes = context.watch<RecipesState>().recipes;
    final theme = Theme.of(context);
    final themeController = context.watch<ThemeController>();

    final favorites = recipes.where((r) => r.favorite).length;
    final rated = recipes.where((r) => r.rating > 0).toList();
    final avgRating = rated.isEmpty
        ? null
        : rated.map((r) => r.rating).reduce((a, b) => a + b) / rated.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final account = <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const CooklyLogo(size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName?.isNotEmpty == true
                                ? user.displayName!
                                : 'Cookly cook',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            user.email ?? '',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _SectionTitle('Appearance'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    key: const Key('themeSelector'),
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('System'),
                      ),
                    ],
                    selected: {themeController.mode},
                    onSelectionChanged: (s) => themeController
                        .setMode(s.first)
                        .catchError(
                          (Object e) => debugPrint('Theme save failed: $e'),
                        ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            OutlinedButton.icon(
              key: const Key('signOutButton'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () => context.read<AuthService>().signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ];
          final kitchen = <Widget>[
            _SectionTitle('Your kitchen'),
            Row(
              children: [
                _Stat(label: 'Recipes', value: '${recipes.length}'),
                const SizedBox(width: 10),
                _Stat(label: 'Favorites', value: '$favorites'),
                const SizedBox(width: 10),
                _Stat(
                  label: 'Avg rating',
                  value: avgRating == null
                      ? '–'
                      : '${avgRating.toStringAsFixed(1)}★',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (final c in RecipeCategory.values)
                      ListTile(
                        dense: true,
                        leading: Icon(c.icon, color: theme.colorScheme.primary),
                        title: Text(c.label),
                        trailing: Text(
                          '${recipes.where((r) => r.category == c).length}',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            BadgeShelf(
              recipes: recipes,
              earnedAt: context.watch<AwardedBadges>().earnedAt,
            ),
          ];

          // Wide screens: account + appearance on the left, kitchen stats
          // on the right, filling the width.
          if (constraints.maxWidth >= Breakpoints.expanded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: account,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: kitchen,
                    ),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [...account, const SizedBox(height: 20), ...kitchen],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
