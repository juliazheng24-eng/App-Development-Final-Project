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
        nutrition: Nutrition(calories: 120, protein: 3, carbs: 18.5, fat: 4),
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
      expect(back.nutrition.calories, 120);
      expect(back.nutrition.carbs, 18.5);
    });

    test('fromMap tolerates missing or bad fields', () {
      final r = Recipe.fromMap('x', {
        'category': 'brunch',
        'difficulty': 42,
        'rating': 9,
        'ingredients': ['ok', 3, null],
      });
      expect(r.title, 'Untitled recipe');
      expect(r.category, RecipeCategory.dinner);
      expect(r.difficulty, Difficulty.easy);
      expect(r.rating, 5);
      expect(r.ingredients, ['ok']);
      expect(r.favorite, isFalse);
      expect(r.nutrition.isEmpty, isTrue);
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

    test('rating is clamped to 0-5 when saving', () {
      expect(const Recipe(title: 'a', rating: 8).toMap()['rating'], 5);
      expect(const Recipe(title: 'a', rating: -2).toMap()['rating'], 0);
    });
  });
}
