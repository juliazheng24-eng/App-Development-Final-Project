import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/recipe_repository.dart';
import '../utils/layout.dart';
import '../widgets/recipe_photo.dart';
import '../widgets/recipe_widgets.dart';
import 'recipe_form_screen.dart';

/// Full recipe view. Updates live if the recipe changes on another device.
class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({
    super.key,
    required this.uid,
    required this.recipeId,
  });

  final String uid;
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<RecipeRepository>();
    return StreamBuilder<Recipe?>(
      stream: repo.watchRecipe(uid, recipeId),
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load this recipe',
              message: '${snap.error}',
            ),
          );
        }
        if (!snap.hasData && snap.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final recipe = snap.data;
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.delete_outline,
              title: 'Recipe not found',
              message: 'It may have been deleted.',
            ),
          );
        }
        return _RecipeDetailView(uid: uid, recipe: recipe);
      },
    );
  }
}

class _RecipeDetailView extends StatelessWidget {
  const _RecipeDetailView({required this.uid, required this.recipe});

  final String uid;
  final Recipe recipe;

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('"${recipe.title}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await context.read<RecipeRepository>().deleteRecipe(uid, recipe.id);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Deleted "${recipe.title}"')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not delete: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repo = context.read<RecipeRepository>();

    return Scaffold(
      appBar: AppBar(
        actions: [
          FavoriteButton(
            favorite: recipe.favorite,
            onPressed: () => repo.setFavorite(uid, recipe.id, !recipe.favorite),
          ),
          IconButton(
            tooltip: 'Edit recipe',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RecipeFormScreen(uid: uid, existing: recipe),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Delete recipe',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final summary = <Widget>[
            _PhotoGallery(recipe: recipe),
            const SizedBox(height: 18),
            Text(
              recipe.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (recipe.category != null)
                  CategoryPill(category: recipe.category!),
                if (recipe.difficulty != null)
                  DifficultyPill(difficulty: recipe.difficulty!),
                if (recipe.servings != null)
                  Text(
                    'Serves ${recipe.servings}',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                StarRating(
                  rating: recipe.rating,
                  size: 26,
                  onChanged: (v) => repo.setRating(uid, recipe.id, v),
                ),
                const SizedBox(width: 8),
                Text(
                  recipe.rating == 0 ? 'Tap to rate' : '${recipe.rating}/5',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _CookedButton(uid: uid, recipe: recipe),
          ];
          final cooking = <Widget>[
            _Heading('Ingredients', count: recipe.ingredients.length),
            if (recipe.ingredients.isEmpty)
              const _Muted('No ingredients added.')
            else
              _IngredientChecklist(
                key: ValueKey('ingredients-${recipe.id}'),
                ingredients: recipe.ingredients,
              ),
            const SizedBox(height: 20),
            _Heading('Instructions', count: recipe.instructions.length),
            if (recipe.instructions.isEmpty)
              const _Muted('No steps added.')
            else
              for (var i = 0; i < recipe.instructions.length; i++)
                _Step(number: i + 1, text: recipe.instructions[i]),
          ];

          // Wide screens: photo + summary on the left, ingredients and
          // steps on the right, using the full width.
          if (constraints.maxWidth >= Breakpoints.expanded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: summary,
                    ),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: cooking,
                    ),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
            children: [...summary, const SizedBox(height: 24), ...cooking],
          );
        },
      ),
    );
  }
}

/// "I cooked this!" — counts the dish toward Little Chef Badges.
class _CookedButton extends StatefulWidget {
  const _CookedButton({required this.uid, required this.recipe});

  final String uid;
  final Recipe recipe;

  @override
  State<_CookedButton> createState() => _CookedButtonState();
}

class _CookedButtonState extends State<_CookedButton> {
  bool _busy = false;

  Future<void> _cooked() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<RecipeRepository>().markCooked(
        widget.uid,
        widget.recipe.id,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Yum! Marked as cooked.')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final times = widget.recipe.timesCooked;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.tonalIcon(
          key: const Key('cookedButton'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: _busy ? null : _cooked,
          icon: const Icon(Icons.restaurant),
          label: const Text('I cooked this!'),
        ),
        Text(
          times == 0
              ? 'Not cooked yet'
              : 'Cooked $times time${times == 1 ? '' : 's'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PhotoGallery extends StatefulWidget {
  const _PhotoGallery({required this.recipe});
  final Recipe recipe;

  @override
  State<_PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<_PhotoGallery> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOut,
  );

  Widget _arrow({required bool next, required int count}) {
    final enabled = next ? _page < count - 1 : _page > 0;
    return IconButton.filledTonal(
      tooltip: next ? 'Next photo' : 'Previous photo',
      onPressed: enabled ? () => _goTo(_page + (next ? 1 : -1)) : null,
      icon: Icon(next ? Icons.chevron_right : Icons.chevron_left),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.recipe.photos;
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: photos.isEmpty
            ? RecipePhoto(photo: null, category: widget.recipe.category)
            : Stack(
                children: [
                  // Allow mouse/trackpad drags too (Flutter web only
                  // enables touch dragging for page views by default).
                  ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: photos.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (_, i) => Semantics(
                        image: true,
                        label: 'Photo ${i + 1} of ${photos.length}',
                        child: RecipePhoto(
                          photo: photos[i],
                          category: widget.recipe.category,
                        ),
                      ),
                    ),
                  ),
                  if (photos.length > 1) ...[
                    Positioned(
                      left: 6,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _arrow(next: false, count: photos.length),
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _arrow(next: true, count: photos.length),
                      ),
                    ),
                  ],
                  if (photos.length > 1)
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < photos.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _page ? 18 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: i == _page
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: scheme.shadow.withValues(alpha: 0.2),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Ingredients you can tick off while cooking (not saved).
class _IngredientChecklist extends StatefulWidget {
  const _IngredientChecklist({super.key, required this.ingredients});
  final List<String> ingredients;

  @override
  State<_IngredientChecklist> createState() => _IngredientChecklistState();
}

class _IngredientChecklistState extends State<_IngredientChecklist> {
  final _checked = <int>{};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < widget.ingredients.length; i++)
            CheckboxListTile(
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: _checked.contains(i),
              onChanged: (v) => setState(
                () => v == true ? _checked.add(i) : _checked.remove(i),
              ),
              title: Text(
                widget.ingredients[i],
                style: _checked.contains(i)
                    ? TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: theme.colorScheme.onSurfaceVariant,
                      )
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});
  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            child: Text(
              '$number',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(text, style: const TextStyle(height: 1.45)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {required this.count});
  final String text;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            text,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (count > 0) ...[
            const SizedBox(width: 8),
            Text(
              '$count',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}
