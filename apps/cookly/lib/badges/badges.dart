import '../models/recipe.dart';

/// Little Chef Badges 🏅 (Feature 8): playful milestones.
///
/// Badges are computed from the user's recipes (pure logic, easy to test).
/// Once earned they are saved on the profile (see BadgeService), so they
/// stay earned even if recipes are deleted later.
class ChefBadge {
  const ChefBadge({
    required this.id,
    required this.emoji,
    required this.name,
    required this.description,
    required this.goal,
    required this.progressOf,
  });

  final String id;
  final String emoji;
  final String name;
  final String description;

  /// Target number for the progress bar (e.g. 10 recipes).
  final int goal;

  /// Current progress toward [goal] for a list of recipes.
  final int Function(List<Recipe> recipes) progressOf;

  bool isEarnedBy(List<Recipe> recipes) => progressOf(recipes) >= goal;

  /// Progress from 0.0 to 1.0.
  double fractionFor(List<Recipe> recipes) =>
      (progressOf(recipes) / goal).clamp(0.0, 1.0);
}

int _saved(List<Recipe> r) => r.length;
int _tried(List<Recipe> r) => r.where((x) => x.hasBeenCooked).length;

ChefBadge _savedBadge(String id, String emoji, String name, int goal) =>
    ChefBadge(
      id: id,
      emoji: emoji,
      name: name,
      description: 'Save $goal recipes',
      goal: goal,
      progressOf: _saved,
    );

ChefBadge _triedBadge(String id, String emoji, String name, int goal) =>
    ChefBadge(
      id: id,
      emoji: emoji,
      name: name,
      description: 'Cook $goal different dishes',
      goal: goal,
      progressOf: _tried,
    );

ChefBadge _firstBadge(
  RecipeCategory category,
  String emoji,
  String name,
  String what,
) => ChefBadge(
  id: 'first_${category.name}',
  emoji: emoji,
  name: name,
  description: 'Cook your first $what',
  goal: 1,
  progressOf: (r) =>
      r.any((x) => x.category == category && x.hasBeenCooked) ? 1 : 0,
);

/// All badges, in the order they're shown on the Profile page.
final List<ChefBadge> allBadges = [
  _savedBadge('saved_10', '📚', 'Recipe Collector', 10),
  _savedBadge('saved_50', '📖', 'Recipe Librarian', 50),
  _savedBadge('saved_100', '🏛️', 'Cookbook Legend', 100),
  _triedBadge('tried_5', '🍳', 'Curious Cook', 5),
  _triedBadge('tried_50', '🧑‍🍳', 'Adventurous Chef', 50),
  _triedBadge('tried_100', '👑', 'Little Chef Master', 100),
  _firstBadge(RecipeCategory.breakfast, '🥞', 'Rise & Shine', 'breakfast'),
  _firstBadge(RecipeCategory.lunch, '🥪', 'Lunch Break', 'lunch'),
  _firstBadge(RecipeCategory.dinner, '🍝', 'Dinner Is Served', 'dinner'),
  _firstBadge(RecipeCategory.dessert, '🍰', 'Sweet Tooth', 'dessert'),
  _firstBadge(RecipeCategory.snack, '🍿', 'Snack Attack', 'snack'),
  _firstBadge(RecipeCategory.drinks, '🍵', 'Sip Sip Hooray', 'drink'),
];

ChefBadge? badgeById(String id) {
  for (final b in allBadges) {
    if (b.id == id) return b;
  }
  return null;
}

/// IDs of every badge the recipes currently qualify for.
Set<String> earnedBadgeIds(List<Recipe> recipes) => {
  for (final b in allBadges)
    if (b.isEarnedBy(recipes)) b.id,
};

/// Badges that should be celebrated now: qualified for but not yet saved
/// on the profile (and not already being celebrated).
List<ChefBadge> newlyEarnedBadges(
  List<Recipe> recipes,
  Set<String> alreadyAwarded,
) => [
  for (final b in allBadges)
    if (!alreadyAwarded.contains(b.id) && b.isEarnedBy(recipes)) b,
];
