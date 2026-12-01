import 'package:cookly/utils/auth_errors.dart';
import 'package:cookly/utils/validators.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email(' cook@example.com '), isNull);
    });

    test('password', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('confirm password', () {
      final check = Validators.confirmPassword(() => 'secret1');
      expect(check(''), isNotNull);
      expect(check('secret2'), 'Passwords do not match');
      expect(check('secret1'), isNull);
    });

    test('recipe title', () {
      expect(Validators.recipeTitle('   '), isNotNull);
      expect(Validators.recipeTitle('a' * 121), isNotNull);
      expect(Validators.recipeTitle('Matcha cookies'), isNull);
    });

    test('optional number', () {
      expect(Validators.optionalNumber(''), isNull);
      expect(Validators.optionalNumber('12.5'), isNull);
      expect(Validators.optionalNumber('abc'), isNotNull);
      expect(Validators.optionalNumber('-1'), isNotNull);
    });
  });

  group('authErrorMessage', () {
    test('maps known codes to friendly text', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'invalid-credential')),
        'Incorrect email or password.',
      );
      expect(
        authErrorMessage(FirebaseAuthException(code: 'email-already-in-use')),
        'An account already exists for that email.',
      );
    });

    test('falls back for unknown errors', () {
      expect(
        authErrorMessage(Exception('boom')),
        contains('Something went wrong'),
      );
    });
  });
}
