import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/recipe.dart';
import 'category_icon.dart';

/// Decodes base64 photos once and reuses the bytes across rebuilds.
class PhotoCache {
  static final _cache = <int, Uint8List>{};
  static const _maxEntries = 60;

  static Uint8List? decode(String base64Photo) {
    final key = base64Photo.hashCode ^ base64Photo.length;
    final hit = _cache[key];
    if (hit != null) return hit;
    try {
      final bytes = base64Decode(base64Photo);
      if (_cache.length >= _maxEntries) _cache.remove(_cache.keys.first);
      _cache[key] = bytes;
      return bytes;
    } on FormatException {
      return null;
    }
  }
}

/// A recipe photo, or a soft placeholder with the category icon.
class RecipePhoto extends StatelessWidget {
  const RecipePhoto({
    super.key,
    required this.photo,
    required this.category,
    this.fit = BoxFit.cover,
  });

  final String? photo;
  final RecipeCategory? category;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final bytes = photo == null ? null : PhotoCache.decode(photo!);
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _placeholder(context),
      );
    }
    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: LayoutBuilder(
        builder: (_, c) => Icon(
          category?.icon ?? Icons.restaurant_outlined,
          color: scheme.primary.withValues(alpha: 0.75),
          size: (c.biggest.shortestSide * 0.38).clamp(18, 72),
        ),
      ),
    );
  }
}
