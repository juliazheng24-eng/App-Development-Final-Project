import 'package:cookly/models/recipe.dart';
import 'package:cookly/screens/home_shell.dart';
import 'package:cookly/screens/sign_in_screen.dart';
import 'package:cookly/services/auth_service.dart';
import 'package:cookly/services/badge_service.dart';
import 'package:cookly/services/recipe_repository.dart';
import 'package:cookly/services/theme_controller.dart';
import 'package:cookly/theme/app_theme.dart';
import 'package:cookly/utils/layout.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('gridColumnsFor', () {
    test('1 column on phones, more as the screen grows, max 5', () {
      expect(gridColumnsFor(360), 1);
      expect(gridColumnsFor(760), 2);
      expect(gridColumnsFor(1200), 3);
      expect(gridColumnsFor(1600), 4);
      expect(gridColumnsFor(3840), 5); // 4K TV
      expect(gridColumnsFor(0), 1);
    });
  });

  Future<void> pumpAt(WidgetTester tester, Size size, Widget home) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = FakeFirebaseFirestore();
    final repo = RecipeRepository(db);
    for (final t in ['Apple pie', 'Banana bread', 'Curry', 'Dumplings']) {
      await repo.addRecipe('u1', Recipe(title: t, rating: 3));
    }
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u1', displayName: 'Julia'),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider(
            create: (_) => AuthService(auth: auth, firestore: db),
          ),
          Provider.value(value: repo),
          Provider(create: (_) => BadgeService(db)),
          ChangeNotifierProvider(create: (_) => ThemeController(db)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget shell() => HomeShell(
    user: MockUser(uid: 'u1', displayName: 'Julia'),
  );

  testWidgets('phone: bottom navigation bar and a single column', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844), shell());
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    final apple = tester.getTopLeft(find.text('Apple pie')).dy;
    final banana = tester.getTopLeft(find.text('Banana bread')).dy;
    expect(banana, greaterThan(apple)); // stacked vertically
  });

  testWidgets('desktop: side rail and cards fill the width in a grid', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1440, 900), shell());
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // First row holds several recipes side by side.
    final apple = tester.getTopLeft(find.text('Apple pie'));
    final banana = tester.getTopLeft(find.text('Banana bread'));
    expect(banana.dy, apple.dy);
    expect(banana.dx, greaterThan(apple.dx));

    // The grid reaches across the screen (no narrow centered column).
    final grid = tester.getRect(find.byKey(const Key('recipeGrid')));
    expect(grid.width, greaterThan(1200));
  });

  testWidgets('sign-in: welcome panel only on wide screens', (tester) async {
    await pumpAt(tester, const Size(390, 844), const SignInScreen());
    expect(
      find.text('Save, organize and cook your favorite recipes.'),
      findsNothing,
    );

    await pumpAt(tester, const Size(1440, 900), const SignInScreen());
    expect(
      find.text('Save, organize and cook your favorite recipes.'),
      findsOneWidget,
    );
  });
}
