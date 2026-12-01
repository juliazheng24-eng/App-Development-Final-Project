import 'package:cookly/models/recipe.dart';
import 'package:cookly/services/recipe_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore db;
  late RecipeRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = RecipeRepository(db);
  });

  test('add, read back and stream a recipe', () async {
    final id = await repo.addRecipe(
      'alice',
      const Recipe(title: 'Avocado Toast', category: RecipeCategory.breakfast),
    );

    final list = await repo.watchRecipes('alice').first;
    expect(list, hasLength(1));
    expect(list.single.id, id);
    expect(list.single.title, 'Avocado Toast');
    expect(list.single.createdAt, isNotNull);
    expect(list.single.lastViewedAt, isNull);
  });

  test("recipes are private to each user", () async {
    await repo.addRecipe('alice', const Recipe(title: 'Alice only'));
    expect(await repo.watchRecipes('bob').first, isEmpty);
  });

  test('update, favorite, rate and mark viewed', () async {
    final id = await repo.addRecipe('alice', const Recipe(title: 'Soup'));
    final original = (await repo.watchRecipe('alice', id).first)!;

    await repo.updateRecipe(
      'alice',
      original.copyWith(title: 'Miso Soup', difficulty: Difficulty.hard),
    );
    await repo.setFavorite('alice', id, true);
    await repo.setRating('alice', id, 7);
    await repo.markViewed('alice', id);

    final r = (await repo.watchRecipe('alice', id).first)!;
    expect(r.title, 'Miso Soup');
    expect(r.difficulty, Difficulty.hard);
    expect(r.favorite, isTrue);
    expect(r.rating, 5);
    expect(r.lastViewedAt, isNotNull);
  });

  test('clear recently viewed keeps the recipes', () async {
    final a = await repo.addRecipe('alice', const Recipe(title: 'A'));
    final b = await repo.addRecipe('alice', const Recipe(title: 'B'));
    await repo.markViewed('alice', a);
    await repo.markViewed('alice', b);

    await repo.clearRecentlyViewed('alice');

    final list = await repo.watchRecipes('alice').first;
    expect(list, hasLength(2));
    expect(list.every((r) => r.lastViewedAt == null), isTrue);
  });

  test('delete removes the recipe', () async {
    final id = await repo.addRecipe('alice', const Recipe(title: 'Gone'));
    await repo.deleteRecipe('alice', id);
    expect(await repo.watchRecipe('alice', id).first, isNull);
  });

  test('"I cooked this!" counts up and editing keeps the count', () async {
    final id = await repo.addRecipe('alice', const Recipe(title: 'Pancakes'));
    await repo.markCooked('alice', id);
    await repo.markCooked('alice', id);
    var r = (await repo.watchRecipe('alice', id).first)!;
    expect(r.timesCooked, 2);
    expect(r.lastCookedAt, isNotNull);

    await repo.updateRecipe('alice', r.copyWith(title: 'Fluffy pancakes'));
    r = (await repo.watchRecipe('alice', id).first)!;
    expect(r.title, 'Fluffy pancakes');
    expect(r.timesCooked, 2);
  });
}
