import '../models/recipe.dart';

/// Pure filtering/sorting helpers for the recipe list (Features 2-5).

/// Filters by title search (Feature 4), category (Feature 2) and favorites
/// (Feature 3). Favorites are always listed first, then newest first.
List<Recipe> filterRecipes(
  List<Recipe> recipes, {
  String query = '',
  RecipeCategory? category,
  bool favoritesOnly = false,
}) {
  final q = query.trim().toLowerCase();
  final result = recipes.where((r) {
    if (favoritesOnly && !r.favorite) return false;
    if (category != null && r.category != category) return false;
    if (q.isNotEmpty && !r.title.toLowerCase().contains(q)) return false;
    return true;
  }).toList();
  result.sort(compareFavoritesFirst);
  return result;
}

/// Favorites first, then most recently updated, then title.
int compareFavoritesFirst(Recipe a, Recipe b) {
  if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
  final at = a.updatedAt ?? a.createdAt;
  final bt = b.updatedAt ?? b.createdAt;
  if (at != null && bt != null && at != bt) return bt.compareTo(at);
  if (at != null && bt == null) return -1;
  if (at == null && bt != null) return 1;
  return a.title.toLowerCase().compareTo(b.title.toLowerCase());
}

/// Recipes the user has opened, most recent first (Feature 5).
List<Recipe> recentlyViewed(List<Recipe> recipes, {int limit = 20}) {
  final viewed = recipes.where((r) => r.lastViewedAt != null).toList()
    ..sort((a, b) => b.lastViewedAt!.compareTo(a.lastViewedAt!));
  return viewed.take(limit).toList();
}

/// Short relative time like "just now", "5m ago", "3h ago", "2d ago".
String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${(diff.inDays / 7).floor()}w ago';
}

/// Page title from the user's name: "Julia's Recipes" ("James' Recipes"
/// for names ending in s). Falls back to "My Recipes" with no name.
String recipesTitle(String? displayName) {
  final first = displayName?.trim().split(RegExp(r'\s+')).first ?? '';
  if (first.isEmpty) return 'My Recipes';
  final possessive = first.toLowerCase().endsWith('s') ? "$first'" : "$first's";
  return '$possessive Recipes';
}
