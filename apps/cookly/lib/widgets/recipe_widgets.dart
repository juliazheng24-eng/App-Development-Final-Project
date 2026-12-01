import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../theme/app_theme.dart';
import 'category_icon.dart';
import 'recipe_photo.dart';

/// Five-star rating. Pass [onChanged] to make it tappable (tap the same
/// star again to clear the rating).
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 18,
  });

  final int rating;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.outline;
    Icon star(int i) => Icon(
      i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
      size: size,
      color: i < rating ? CooklyColors.star : muted,
    );

    // Read-only: one label for the whole row.
    if (onChanged == null) {
      return Semantics(
        label: rating == 0 ? 'Not rated' : 'Rated $rating out of 5 stars',
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, star),
        ),
      );
    }

    // Interactive: each star is its own 48px button for touch and
    // screen readers ("Rate 3 stars", selected when it's the current one).
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final value = i + 1;
        return Semantics(
          button: true,
          selected: rating == value,
          label: 'Rate $value star${value == 1 ? '' : 's'}',
          excludeSemantics: true,
          child: InkResponse(
            radius: 24,
            onTap: () => onChanged!(rating == value ? 0 : value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Center(child: star(i)),
            ),
          ),
        );
      }),
    );
  }
}

/// Small pill showing a recipe's difficulty.
class DifficultyPill extends StatelessWidget {
  const DifficultyPill({super.key, required this.difficulty});

  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dots = Difficulty.values.indexOf(difficulty) + 1;
    return _Pill(
      background: scheme.surfaceContainerHigh,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Icon(
                Icons.circle,
                size: 6,
                color: i < dots ? scheme.primary : scheme.outlineVariant,
              ),
            ),
          const SizedBox(width: 4),
          Text(difficulty.label, style: _pillText(context)),
        ],
      ),
    );
  }
}

/// Small pill showing a recipe's category.
class CategoryPill extends StatelessWidget {
  const CategoryPill({super.key, required this.category});

  final RecipeCategory category;

  @override
  Widget build(BuildContext context) {
    return _Pill(
      background: Theme.of(context).colorScheme.primaryContainer,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 13),
          const SizedBox(width: 4),
          Text(category.label, style: _pillText(context)),
        ],
      ),
    );
  }
}

TextStyle? _pillText(BuildContext context) =>
    Theme.of(context).textTheme.labelSmall
        ?.copyWith(fontWeight: FontWeight.w600, fontSize: 11.5);

class _Pill extends StatelessWidget {
  const _Pill({required this.child, required this.background});

  final Widget child;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

/// List row for a recipe: photo, title, category, difficulty, rating, heart.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.onFavoriteToggle,
    this.subtitle,
  });

  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteToggle;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox.square(
                  dimension: 76,
                  child: RecipePhoto(
                    photo: recipe.photos.isEmpty ? null : recipe.photos.first,
                    category: recipe.category,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (recipe.category != null ||
                        recipe.difficulty != null) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (recipe.category != null)
                            CategoryPill(category: recipe.category!),
                          if (recipe.difficulty != null)
                            DifficultyPill(difficulty: recipe.difficulty!),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StarRating(rating: recipe.rating, size: 15),
                        if (subtitle != null) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              subtitle!,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (onFavoriteToggle != null)
                FavoriteButton(
                  favorite: recipe.favorite,
                  onPressed: onFavoriteToggle!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Heart toggle for favorites (Feature 3).
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.favorite,
    required this.onPressed,
  });

  final bool favorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
      onPressed: onPressed,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: Icon(
          favorite ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(favorite),
          color: favorite
              ? const Color(0xFFD9776B)
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Friendly centered message for empty lists.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}
