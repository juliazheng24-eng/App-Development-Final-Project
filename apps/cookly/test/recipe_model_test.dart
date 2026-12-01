import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookly/models/recipe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Recipe serialization', () {
    test('toMap/fromMap round-trips every field', () {
      const recipe = Recipe(
        title: '  Matcha Latte ',
        ingredients: ['1 tsp matcha', '1 cup oat milk'],
        instructions: ['Whisk matcha', 'Add warm milk'],
        photos: ['abc123'],
        category: RecipeCategory.drinks,
        difficulty: Difficulty.medium,
        rating: 4,
        favorite: true,
        servings: 1,
      );

      final map = recipe.toMap();
      expect(map['title'], 'Matcha Latte');
      expect(map['titleLower'], 'matcha latte');
      expect(map['category'], 'drinks');
      expect(map['difficulty'], 'medium');

      final back = Recipe.fromMap('id1', map);
      expect(back.id, 'id1');
      expect(back.title, 'Matcha Latte');
      expect(back.ingredients, recipe.ingredients);
      expect(back.instructions, recipe.instructions);
      expect(back.photos, ['abc123']);
      expect(back.category, RecipeCategory.drinks);
      expect(back.difficulty, Difficulty.medium);
      expect(back.rating, 4);
      expect(back.favorite, isTrue);
      expect(back.servings, 1);
    });

    test('fromMap tolerates missing or bad fields', () {
      final r = Recipe.fromMap('x', {
        'category': 'brunch',
        'difficulty': 42,
        'rating': 9,
        'ingredients': ['ok', 3, null],
      });
      expect(r.title, 'Untitled recipe');
      expect(r.category, isNull);
      expect(r.difficulty, isNull);
      expect(r.rating, 5);
      expect(r.ingredients, ['ok']);
      expect(r.favorite, isFalse);
      expect(r.lastViewedAt, isNull);
    });

    test('reads Firestore timestamps', () {
      final t = DateTime(2026, 12, 1, 9, 30);
      final r = Recipe.fromMap('x', {
        'title': 'Toast',
        'lastViewedAt': Timestamp.fromDate(t),
      });
      expect(r.lastViewedAt, t);
    });

    test('a title-only recipe saves with every other field empty', () {
      final map = const Recipe(title: 'Just a title').toMap();
      expect(map['title'], 'Just a title');
      expect(map['category'], isNull);
      expect(map['difficulty'], isNull);
      expect(map['rating'], 0);
      expect(map['ingredients'], isEmpty);
      expect(map['photos'], isEmpty);
      expect(map['servings'], isNull);
    });

    test('rating is clamped to 0-5 when saving', () {
      expect(const Recipe(title: 'a', rating: 8).toMap()['rating'], 5);
      expect(const Recipe(title: 'a', rating: -2).toMap()['rating'], 0);
    });
  });
}
