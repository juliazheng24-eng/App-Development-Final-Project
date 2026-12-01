import 'package:flutter/material.dart';

import '../models/recipe.dart';

/// Simple line icons for each meal category (used in chips, pills,
/// photo placeholders and stats). Icons render instantly on every
/// platform, unlike emoji which load a font on the web.
extension RecipeCategoryIcon on RecipeCategory {
  IconData get icon => switch (this) {
    RecipeCategory.breakfast => Icons.egg_alt_outlined,
    RecipeCategory.lunch => Icons.lunch_dining_outlined,
    RecipeCategory.dinner => Icons.dinner_dining_outlined,
    RecipeCategory.dessert => Icons.cake_outlined,
    RecipeCategory.snack => Icons.cookie_outlined,
    RecipeCategory.drinks => Icons.local_cafe_outlined,
  };
}
