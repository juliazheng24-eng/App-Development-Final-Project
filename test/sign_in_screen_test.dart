import 'package:cookly/screens/sign_in_screen.dart';
import 'package:cookly/services/auth_service.dart';
import 'package:cookly/theme/app_theme.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  Future<MockFirebaseAuth> pumpSignIn(WidgetTester tester) async {
    final auth = MockFirebaseAuth(
      mockUser: MockUser(uid: 'u1', email: 'cook@example.com'),
    );
    await tester.pumpWidget(
      Provider(
        create: (_) =>
            AuthService(auth: auth, firestore: FakeFirebaseFirestore()),
        child: MaterialApp(theme: AppTheme.light, home: const SignInScreen()),
      ),
    );
    return auth;
  }

  testWidgets('shows validation errors for empty fields', (tester) async {
    await pumpSignIn(tester);
    await tester.tap(find.byKey(const Key('signInButton')));
    await tester.pump();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('signs in with valid email and password', (tester) async {
    final auth = await pumpSignIn(tester);
    await tester.enterText(
      find.byKey(const Key('signInEmail')),
      'cook@example.com',
    );
    await tester.enterText(find.byKey(const Key('signInPassword')), 'secret1');
    await tester.tap(find.byKey(const Key('signInButton')));
    await tester.pump();

    expect(auth.currentUser, isNotNull);
    expect(auth.currentUser!.email, 'cook@example.com');
  });

  testWidgets('shows the Cookly brand and sign-up link', (tester) async {
    await pumpSignIn(tester);
    expect(find.text('Cookly'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });
}
