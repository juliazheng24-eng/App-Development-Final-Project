import 'package:cookly/models/recipe.dart';
import 'package:cookly/utils/recipe_filters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 12, 1);
  final recipes = [
    Recipe(
      id: 'pancakes',
      title: 'Matcha Pancakes',
      category: RecipeCategory.breakfast,
      updatedAt: day,
    ),
    Recipe(
      id: 'latte',
      title: 'Iced Matcha Latte',
      category: RecipeCategory.drinks,
      favorite: true,
      updatedAt: day.subtract(const Duration(days: 3)),
      lastViewedAt: day.add(const Duration(hours: 1)),
    ),
    Recipe(
      id: 'pasta',
      title: 'Pesto Pasta',
      category: RecipeCategory.dinner,
      updatedAt: day.add(const Duration(days: 1)),
      lastViewedAt: day.add(const Duration(hours: 5)),
    ),
  ];

  group('filterRecipes', () {
    test('search matches title case-insensitively', () {
      final ids = filterRecipes(recipes, query: '  MATCHA ').map((r) => r.id);
      expect(ids, ['latte', 'pancakes']);
    });

    test('filters by category', () {
      final r = filterRecipes(recipes, category: RecipeCategory.dinner);
      expect(r.map((e) => e.id), ['pasta']);
    });

    test('favorites only', () {
      final r = filterRecipes(recipes, favoritesOnly: true);
      expect(r.map((e) => e.id), ['latte']);
    });

    test('favorites first, then most recently updated', () {
      final r = filterRecipes(recipes);
      expect(r.map((e) => e.id), ['latte', 'pasta', 'pancakes']);
    });

    test('filters combine', () {
      final r = filterRecipes(
        recipes,
        query: 'matcha',
        category: RecipeCategory.breakfast,
      );
      expect(r.map((e) => e.id), ['pancakes']);
    });
  });

  group('recentlyViewed', () {
    test('only viewed recipes, newest view first', () {
      expect(recentlyViewed(recipes).map((r) => r.id), ['pasta', 'latte']);
    });

    test('respects the limit', () {
      expect(recentlyViewed(recipes, limit: 1).map((r) => r.id), ['pasta']);
    });
  });

  test('timeAgo', () {
    final now = DateTime(2026, 12, 1, 12);
    expect(
      timeAgo(now.subtract(const Duration(seconds: 20)), now: now),
      'just now',
    );
    expect(
      timeAgo(now.subtract(const Duration(minutes: 5)), now: now),
      '5m ago',
    );
    expect(timeAgo(now.subtract(const Duration(hours: 3)), now: now), '3h ago');
    expect(timeAgo(now.subtract(const Duration(days: 2)), now: now), '2d ago');
    expect(timeAgo(now.subtract(const Duration(days: 15)), now: now), '2w ago');
  });

  group('recipesTitle', () {
    test('uses the first name possessively', () {
      expect(recipesTitle('Julia Zheng'), "Julia's Recipes");
      expect(recipesTitle('  Ben  '), "Ben's Recipes");
    });

    test('names ending in s get a trailing apostrophe', () {
      expect(recipesTitle('James'), "James' Recipes");
    });

    test('falls back without a name', () {
      expect(recipesTitle(null), 'My Recipes');
      expect(recipesTitle('   '), 'My Recipes');
    });
  });
}
