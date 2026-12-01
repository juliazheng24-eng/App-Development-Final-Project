import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/recipe_repository.dart';
import '../utils/recipe_filters.dart';
import '../widgets/category_icon.dart';
import '../widgets/recipe_widgets.dart';
import 'home_shell.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';

/// Main recipe list: search (Feature 4), categories (Feature 2) and
/// a favorites-only filter (Feature 3). Favorites always sort to the top.
class RecipesTab extends StatefulWidget {
  const RecipesTab({super.key});

  @override
  State<RecipesTab> createState() => _RecipesTabState();
}

class _RecipesTabState extends State<RecipesTab> {
  final _search = TextEditingController();
  RecipeCategory? _category;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openAdd(String uid) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => RecipeFormScreen(uid: uid)));
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<User>().uid;
    final state = context.watch<RecipesState>();
    final repo = context.read<RecipeRepository>();
    final visible = filterRecipes(
      state.recipes,
      query: _search.text,
      category: _category,
      favoritesOnly: _favoritesOnly,
    );
    final name = context.watch<User>().displayName?.split(' ').first;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name == null || name.isEmpty ? 'Hello!' : 'Hi, $name',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const Text('My Recipes'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addRecipeButton'),
        onPressed: () => _openAdd(uid),
        icon: const Icon(Icons.add),
        label: const Text('New recipe'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SearchBar(
                  key: const Key('recipeSearch'),
                  controller: _search,
                  hintText: 'Search recipes by title',
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor: WidgetStatePropertyAll(
                    Theme.of(context).colorScheme.surface,
                  ),
                  side: WidgetStatePropertyAll(
                    BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  leading: const Icon(Icons.search),
                  trailing: [
                    if (_search.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_search.clear),
                      ),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
              ),
              // A Row in a horizontal scroll view lets each chip size itself
              // (a fixed-height ListView squeezed the chips and clipped labels).
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    FilterChip(
                      key: const Key('favoritesFilter'),
                      avatar: Icon(
                        _favoritesOnly ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: const Color(0xFFD9776B),
                      ),
                      showCheckmark: false,
                      label: const Text('Favorites'),
                      selected: _favoritesOnly,
                      onSelected: (v) => setState(() => _favoritesOnly = v),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final c in RecipeCategory.values) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        avatar: Icon(c.icon, size: 18),
                        label: Text(c.label),
                        selected: _category == c,
                        onSelected: (sel) =>
                            setState(() => _category = sel ? c : null),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: _buildList(context, state, visible, uid, repo)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    RecipesState state,
    List<Recipe> visible,
    String uid,
    RecipeRepository repo,
  ) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load recipes',
        message: 'Check your connection and try again.\n${state.error}',
      );
    }
    if (state.recipes.isEmpty) {
      return EmptyState(
        icon: Icons.restaurant_menu,
        title: 'No recipes yet',
        message:
            'Save your first recipe with a title, ingredients, '
            'steps and photos.',
        action: FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => _openAdd(uid),
          icon: const Icon(Icons.add),
          label: const Text('Add a recipe'),
        ),
      );
    }
    if (visible.isEmpty) {
      return EmptyState(
        icon: _favoritesOnly ? Icons.favorite_border : Icons.search_off,
        title: 'Nothing matches',
        message: _favoritesOnly
            ? 'Tap the heart on a recipe to add it to your favorites.'
            : 'Try a different search or category.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final r = visible[i];
        return RecipeCard(
          key: ValueKey(r.id),
          recipe: r,
          onTap: () => openRecipe(context, uid, r.id),
          onFavoriteToggle: () => repo.setFavorite(uid, r.id, !r.favorite),
        );
      },
    );
  }
}

/// Opens a recipe and records it as recently viewed (Feature 5).
void openRecipe(BuildContext context, String uid, String recipeId) {
  context
      .read<RecipeRepository>()
      .markViewed(uid, recipeId)
      .catchError((Object e) => debugPrint('Could not record view: $e'));
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => RecipeDetailScreen(uid: uid, recipeId: recipeId),
    ),
  );
}
