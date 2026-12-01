import 'package:flutter/material.dart';

/// The Cookly logo tile (fork, spoon and knife on matcha green).
class CooklyLogo extends StatelessWidget {
  const CooklyLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/branding/cookly_logo.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Cookly logo',
    );
  }
}

/// Logo with the "Cookly" wordmark and an optional tagline.
class CooklyBrand extends StatelessWidget {
  const CooklyBrand({super.key, this.tagline});

  final String? tagline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CooklyLogo(size: 84),
        const SizedBox(height: 16),
        Text(
          'Cookly',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: theme.colorScheme.onSurface,
          ),
        ),
        if (tagline != null) ...[
          const SizedBox(height: 6),
          Text(
            tagline!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
