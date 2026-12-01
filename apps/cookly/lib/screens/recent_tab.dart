import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/recipe_repository.dart';
import '../utils/recipe_filters.dart';
import '../widgets/recipe_widgets.dart';
import 'home_shell.dart';
import 'recipes_tab.dart';

/// Recipes the user recently opened, newest first (Feature 5).
class RecentTab extends StatelessWidget {
  const RecentTab({super.key});

  Future<void> _clear(BuildContext context, String uid) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear recently viewed?'),
        content: const Text(
          'Your recipes stay saved; only this history is cleared.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await context.read<RecipeRepository>().clearRecentlyViewed(uid);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not clear history: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<User>().uid;
    final state = context.watch<RecipesState>();
    final recent = recentlyViewed(state.recipes);
    final repo = context.read<RecipeRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recently Viewed'),
        actions: [
          if (recent.isNotEmpty)
            TextButton(
              onPressed: () => _clear(context, uid),
              child: const Text('Clear'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: state.loading
              ? const Center(child: CircularProgressIndicator())
              : recent.isEmpty
              ? const EmptyState(
                  icon: Icons.history,
                  title: 'Nothing viewed yet',
                  message:
                      'Recipes you open will show up here so you '
                      'can jump back to them quickly.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: recent.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final r = recent[i];
                    return RecipeCard(
                      key: ValueKey(r.id),
                      recipe: r,
                      subtitle: 'Viewed ${timeAgo(r.lastViewedAt!)}',
                      onTap: () => openRecipe(context, uid, r.id),
                      onFavoriteToggle: () =>
                          repo.setFavorite(uid, r.id, !r.favorite),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
