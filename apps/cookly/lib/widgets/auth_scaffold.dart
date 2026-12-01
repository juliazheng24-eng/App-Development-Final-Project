import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/layout.dart';

/// Layout shared by the sign-in and sign-up screens.
///
/// Phones/tablets: the form is centered. Wide screens: a matcha welcome
/// panel fills the left half and the form sits on the right, so the page
/// uses the whole screen.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child, this.showBack = false});

  final Widget child;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final form = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AutofillGroup(child: child),
        ),
      ),
    );
    return Scaffold(
      appBar: showBack ? AppBar() : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < Breakpoints.expanded) return form;
            return Row(
              children: [
                const Expanded(child: _WelcomePanel()),
                Expanded(child: form),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const onPanel = Color(0xFFFAF5E8);
    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: onPanel, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleMedium?.copyWith(color: onPanel),
            ),
          ),
        ],
      ),
    );
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [CooklyColors.matcha, CooklyColors.matchaDeep],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(48),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Save, organize and cook your favorite recipes.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: onPanel,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 28),
                point(
                  Icons.menu_book_outlined,
                  'Ingredients, steps and photos',
                ),
                point(
                  Icons.star_outline_rounded,
                  'Ratings, favorites and search',
                ),
                point(Icons.sync, 'Synced in real time on every device'),
                point(Icons.lock_outline, 'Private to your account'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline error message shown above a form's submit button.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.onErrorContainer, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
