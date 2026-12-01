/// Form validators. Each returns an error message, or null when valid.
class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your email';
    if (!_email.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter your password';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if ((value ?? '').isEmpty) return 'Confirm your password';
      if (value != original()) return 'Passwords do not match';
      return null;
    };
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your name';
    if (v.length > 50) return 'Name is too long';
    return null;
  }

  static String? recipeTitle(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Give your recipe a title';
    if (v.length > 120) return 'Title must be 120 characters or less';
    return null;
  }

  /// Optional non-negative number field.
  static String? optionalNumber(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final n = num.tryParse(v);
    if (n == null || n < 0) return 'Enter a number';
    return null;
  }
}
