import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../badges/badges.dart';
import '../models/recipe.dart';

/// "Little Chef Badges 🏅" section on the Profile page: earned badges in
/// color with the date, locked ones greyed out with a progress bar.
class BadgeShelf extends StatelessWidget {
  const BadgeShelf({super.key, required this.recipes, required this.earnedAt});

  final List<Recipe> recipes;

  /// Saved badges (null while loading).
  final Map<String, DateTime>? earnedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final earned = earnedAt ?? const {};
    final count = allBadges.where((b) => earned.containsKey(b.id)).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Little Chef Badges 🏅',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Text(
                '$count of ${allBadges.length}',
                key: const Key('badgeCount'),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 10.0;
                final columns = (constraints.maxWidth / 150).floor().clamp(
                  2,
                  6,
                );
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final b in allBadges)
                      SizedBox(
                        width: width,
                        child: _BadgeTile(
                          badge: b,
                          earnedAt: earned[b.id],
                          progress: b.progressOf(recipes),
                          fraction: b.fractionFor(recipes),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            'Tap "I cooked this!" on a recipe to count a dish you tried.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    required this.badge,
    required this.earnedAt,
    required this.progress,
    required this.fraction,
  });

  final ChefBadge badge;
  final DateTime? earnedAt;
  final int progress;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final earned = earnedAt != null;
    final shown = progress.clamp(0, badge.goal);

    return Semantics(
      container: true,
      label: earned
          ? '${badge.name}, earned. ${badge.description}.'
          : '${badge.name}, locked. ${badge.description}. '
                '$shown of ${badge.goal}.',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        decoration: BoxDecoration(
          color: earned ? scheme.primaryContainer : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: earned
                ? scheme.primary.withValues(alpha: 0.35)
                : scheme.outlineVariant,
          ),
        ),
        child: Column(
          children: [
            SizedBox.square(
              dimension: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: earned ? 1 : 0.3,
                    child: Text(
                      badge.emoji,
                      style: const TextStyle(fontSize: 30),
                    ),
                  ),
                  if (!earned)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              badge.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: earned ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              badge.description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontSize: 11.5,
              ),
            ),
            const SizedBox(height: 8),
            if (earned)
              Text(
                'Earned ${DateFormat.MMMd().format(earnedAt!)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 11.5,
                ),
              )
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 5,
                  backgroundColor: scheme.outlineVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$shown / ${badge.goal}',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
