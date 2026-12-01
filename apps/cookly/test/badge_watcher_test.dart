import 'package:cookly/models/recipe.dart';
import 'package:cookly/screens/badge_watcher.dart';
import 'package:cookly/screens/home_shell.dart';
import 'package:cookly/services/badge_service.dart';
import 'package:cookly/services/recipe_repository.dart';
import 'package:cookly/theme/app_theme.dart';
import 'package:cookly/widgets/badge_celebration.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Lets real async work (fake Firestore streams and writes) finish, then
/// renders a few frames.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late FakeFirebaseFirestore db;
  late RecipeRepository repo;
  late BadgeService badges;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = RecipeRepository(db);
    badges = BadgeService(db);
  });

  Future<void> pumpWatcher(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<User>.value(value: MockUser(uid: 'u1')),
          Provider.value(value: badges),
          StreamProvider<RecipesState>(
            initialData: const RecipesState.loading(),
            create: (_) => repo.watchRecipes('u1').map(RecipesState.data),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const BadgeWatcher(child: Scaffold(body: Text('home'))),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('reaching a milestone saves the badge and pops up once', (
    tester,
  ) async {
    for (var i = 0; i < 9; i++) {
      await tester.runAsync(
        () => repo.addRecipe('u1', Recipe(title: 'Recipe $i')),
      );
    }
    await pumpWatcher(tester);
    expect(find.text('Badge unlocked!'), findsNothing);

    // 10th recipe -> "Recipe Collector".
    await tester.runAsync(
      () => repo.addRecipe('u1', const Recipe(title: 'Recipe 10')),
    );
    await settle(tester);

    expect(find.text('Badge unlocked!'), findsOneWidget);
    expect(find.textContaining('Recipe Collector'), findsOneWidget);
    final saved = (await tester.runAsync(
      () => badges.watchAwarded('u1').first,
    ))!;
    expect(saved.keys, contains('saved_10'));

    // The popup goes away by itself.
    await tester.pump(badgeCelebrationDuration);
    await tester.pump();
    expect(find.text('Badge unlocked!'), findsNothing);

    // More changes don't celebrate the same badge again.
    await tester.runAsync(
      () => repo.addRecipe('u1', const Recipe(title: 'Recipe 11')),
    );
    await settle(tester);
    expect(find.text('Badge unlocked!'), findsNothing);
  });

  testWidgets('already-earned badges are not celebrated on startup', (
    tester,
  ) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => repo.addRecipe('u1', Recipe(title: 'Recipe $i')),
      );
    }
    await tester.runAsync(() => badges.award('u1', ['saved_10']));
    await pumpWatcher(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Badge unlocked!'), findsNothing);
  });

  testWidgets('cooking your first dessert unlocks Sweet Tooth', (tester) async {
    final id = (await tester.runAsync(
      () => repo.addRecipe(
        'u1',
        const Recipe(title: 'Matcha cake', category: RecipeCategory.dessert),
      ),
    ))!;
    await pumpWatcher(tester);
    expect(find.text('Badge unlocked!'), findsNothing);

    await tester.runAsync(() => repo.markCooked('u1', id));
    await settle(tester);
    expect(find.textContaining('Sweet Tooth'), findsOneWidget);

    await tester.tap(find.text('Badge unlocked!')); // tap to dismiss
    await tester.pump();
    expect(find.text('Badge unlocked!'), findsNothing);
  });
}
