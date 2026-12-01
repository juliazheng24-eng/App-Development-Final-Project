import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/recipe_repository.dart';
import 'recent_tab.dart';
import 'recipes_tab.dart';
import 'settings_tab.dart';

/// Signed-in app: Recipes, Recently viewed and Settings tabs.
///
/// The user's recipes are streamed once here and shared by every tab, so
/// all screens update in real time when data changes on any device.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});

  final User user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  late final Stream<List<Recipe>> _recipes = context
      .read<RecipeRepository>()
      .watchRecipes(widget.user.uid);

  @override
  Widget build(BuildContext context) {
    const tabs = [RecipesTab(), RecentTab(), SettingsTab()];
    return MultiProvider(
      providers: [
        Provider<User>.value(value: widget.user),
        StreamProvider<RecipesState>(
          initialData: const RecipesState.loading(),
          create: (_) => _recipes.map(RecipesState.data),
          catchError: (_, error) => RecipesState.error(error),
        ),
      ],
      child: Scaffold(
        body: IndexedStack(index: _tab, children: tabs),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Recipes',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'Recent',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading / loaded / error state of the live recipe list.
class RecipesState {
  const RecipesState.loading()
    : recipes = const [],
      loading = true,
      error = null;
  const RecipesState.data(this.recipes) : loading = false, error = null;
  const RecipesState.error(this.error) : recipes = const [], loading = false;

  final List<Recipe> recipes;
  final bool loading;
  final Object? error;
}
