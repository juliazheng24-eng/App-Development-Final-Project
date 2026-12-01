import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/recipe_repository.dart';
import '../utils/layout.dart';
import '../widgets/cookly_logo.dart';
import 'badge_watcher.dart';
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
      // Awards Little Chef Badges and pops up the celebration.
      child: BadgeWatcher(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final body = IndexedStack(index: _tab, children: tabs);
            // Phones: bottom navigation bar.
            if (width < Breakpoints.medium) {
              return Scaffold(
                body: body,
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _tab,
                  onDestinationSelected: _select,
                  destinations: [
                    for (final d in _destinations)
                      NavigationDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: d.label,
                      ),
                  ],
                ),
              );
            }
            // Tablets, laptops, desktops, TVs: side rail + full-width content.
            final extended = width >= Breakpoints.large;
            return Scaffold(
              body: SafeArea(
                child: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _tab,
                      onDestinationSelected: _select,
                      extended: extended,
                      minExtendedWidth: 200,
                      labelType: extended
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: extended
                            ? const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CooklyLogo(size: 40),
                                  SizedBox(width: 10),
                                  Text(
                                    'Cookly',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              )
                            : const CooklyLogo(size: 40),
                      ),
                      destinations: [
                        for (final d in _destinations)
                          NavigationRailDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.selectedIcon),
                            label: Text(d.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _select(int i) => setState(() => _tab = i);

  static const _destinations = [
    (
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      label: 'Recipes',
    ),
    (
      icon: Icons.history_outlined,
      selectedIcon: Icons.history,
      label: 'Recent',
    ),
    (icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Profile'),
  ];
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
