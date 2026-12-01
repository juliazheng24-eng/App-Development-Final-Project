import 'package:cookly/badges/badges.dart';
import 'package:cookly/models/recipe.dart';
import 'package:flutter_test/flutter_test.dart';

List<Recipe> saved(int n, {int cooked = 0, RecipeCategory? category}) => [
  for (var i = 0; i < n; i++)
    Recipe(
      id: 'r$i',
      title: 'Recipe $i',
      category: category,
      timesCooked: i < cooked ? 1 : 0,
    ),
];

void main() {
  test('there are 12 badges with unique ids', () {
    expect(allBadges, hasLength(12));
    expect(allBadges.map((b) => b.id).toSet(), hasLength(12));
  });

  test('saved-recipe milestones: 10, 50, 100', () {
    expect(earnedBadgeIds(saved(9)), isNot(contains('saved_10')));
    expect(earnedBadgeIds(saved(10)), contains('saved_10'));
    expect(earnedBadgeIds(saved(49)), isNot(contains('saved_50')));
    expect(earnedBadgeIds(saved(50)), containsAll(['saved_10', 'saved_50']));
    expect(earnedBadgeIds(saved(100)), contains('saved_100'));
  });

  test('tried-dish milestones count different dishes cooked: 5, 50, 100', () {
    expect(earnedBadgeIds(saved(10, cooked: 4)), isNot(contains('tried_5')));
    expect(earnedBadgeIds(saved(10, cooked: 5)), contains('tried_5'));
    expect(earnedBadgeIds(saved(60, cooked: 50)), contains('tried_50'));
    expect(earnedBadgeIds(saved(100, cooked: 100)), contains('tried_100'));
  });

  test('cooking one recipe many times counts as one dish', () {
    final recipes = [const Recipe(id: 'a', title: 'Toast', timesCooked: 9)];
    expect(badgeById('tried_5')!.progressOf(recipes), 1);
  });

  test('first-of-a-kind badges need a cooked recipe in that category', () {
    const cake = Recipe(title: 'Cake', category: RecipeCategory.dessert);
    expect(earnedBadgeIds([cake]), isNot(contains('first_dessert')));
    expect(
      earnedBadgeIds([cake.copyWith(timesCooked: 1)]),
      contains('first_dessert'),
    );
    const latte = Recipe(
      title: 'Latte',
      category: RecipeCategory.drinks,
      timesCooked: 2,
    );
    expect(earnedBadgeIds([latte]), contains('first_drinks'));
    expect(earnedBadgeIds([latte]), isNot(contains('first_dinner')));
  });

  test('every category has a first-cook badge', () {
    for (final c in RecipeCategory.values) {
      expect(badgeById('first_${c.name}'), isNotNull, reason: c.name);
    }
  });

  test('newlyEarnedBadges skips badges already awarded', () {
    final recipes = saved(10, cooked: 5, category: RecipeCategory.lunch);
    final fresh = newlyEarnedBadges(recipes, {'saved_10'}).map((b) => b.id);
    expect(fresh, containsAll(['tried_5', 'first_lunch']));
    expect(fresh, isNot(contains('saved_10')));
  });

  test('progress fraction is clamped to 0..1', () {
    final b = badgeById('saved_10')!;
    expect(b.fractionFor(saved(3)), closeTo(0.3, 1e-9));
    expect(b.fractionFor(saved(40)), 1.0);
  });
}
