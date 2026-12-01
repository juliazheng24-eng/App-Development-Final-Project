import 'package:cookly/screens/recipe_form_screen.dart';
import 'package:cookly/services/recipe_repository.dart';
import 'package:cookly/theme/app_theme.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  late FakeFirebaseFirestore db;
  late RecipeRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = RecipeRepository(db);
  });

  Future<void> pumpForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Provider.value(
        value: repo,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const RecipeFormScreen(uid: 'alice'),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('cannot save without a title', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.byKey(const Key('saveRecipeButton')));
    await tester.pumpAndSettle();

    expect(find.text('Give your recipe a title'), findsOneWidget);
    expect(find.byType(RecipeFormScreen), findsOneWidget);
    expect(await repo.watchRecipes('alice').first, isEmpty);
  });

  testWidgets('saves with only a title (everything else optional)', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(
      find.byKey(const Key('recipeTitleField')),
      'Plain toast',
    );
    await tester.tap(find.byKey(const Key('saveRecipeButton')));
    await tester.pumpAndSettle();

    final saved = await repo.watchRecipes('alice').first;
    expect(saved, hasLength(1));
    expect(saved.single.title, 'Plain toast');
    expect(saved.single.category, isNull);
    expect(saved.single.difficulty, isNull);
    expect(saved.single.rating, 0);
    expect(saved.single.ingredients, isEmpty);
    expect(saved.single.photos, isEmpty);
    expect(find.byType(RecipeFormScreen), findsNothing);
  });

  testWidgets('"Next" on the last filled ingredient adds a new row', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(find.byKey(const Key('ingredient0')), 'Bread');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ingredient1')), findsOneWidget);
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('ingredient1')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.focusNode.hasFocus, isTrue);
  });

  testWidgets('stars have accessible labels', (tester) async {
    await pumpForm(tester);
    expect(find.bySemanticsLabel('Rate 3 stars'), findsOneWidget);
  });
}
