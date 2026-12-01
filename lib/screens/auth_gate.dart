import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/theme_controller.dart';
import '../widgets/cookly_logo.dart';
import 'home_shell.dart';
import 'sign_in_screen.dart';

/// Shows the sign-in flow or the app, depending on the auth state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    return StreamBuilder<User?>(
      stream: auth.userChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CooklyLogo(size: 88)));
        }
        final user = snapshot.data;
        // Follow this user's saved light/dark preference.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => context.read<ThemeController>().attachUser(user?.uid),
        );
        if (user == null) return const SignInScreen();
        return HomeShell(key: ValueKey(user.uid), user: user);
      },
    );
  }
}
