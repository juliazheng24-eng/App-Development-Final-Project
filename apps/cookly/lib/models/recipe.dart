import 'package:cloud_firestore/cloud_firestore.dart';

/// Meal category a recipe belongs to (Feature 2). Optional on a recipe.
enum RecipeCategory {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  dessert('Dessert'),
  snack('Snack'),
  drinks('Drinks');

  const RecipeCategory(this.label);
  final String label;

  /// The matching category, or null when unset or unknown.
  static RecipeCategory? fromName(Object? name) {
    for (final c in RecipeCategory.values) {
      if (c.name == name) return c;
    }
    return null;
  }
}

/// How hard a recipe is to cook (Feature 6). Optional on a recipe.
enum Difficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  const Difficulty(this.label);
  final String label;

  /// The matching difficulty, or null when unset or unknown.
  static Difficulty? fromName(Object? name) {
    for (final d in Difficulty.values) {
      if (d.name == name) return d;
    }
    return null;
  }
}

/// A recipe saved by one user. Stored at users/{uid}/recipes/{id}.
///
/// Only [title] is required; every other field is optional.
class Recipe {
  const Recipe({
    this.id = '',
    required this.title,
    this.ingredients = const [],
    this.instructions = const [],
    this.photos = const [],
    this.category,
    this.difficulty,
    this.rating = 0,
    this.favorite = false,
    this.servings,
    this.createdAt,
    this.updatedAt,
    this.lastViewedAt,
    this.timesCooked = 0,
    this.lastCookedAt,
  });

  /// Max number of photos per recipe (photos are stored in the document).
  static const maxPhotos = 4;

  final String id;
  final String title;
  final List<String> ingredients;
  final List<String> instructions;

  /// Compressed JPEG photos, base64-encoded.
  final List<String> photos;
  final RecipeCategory? category;
  final Difficulty? difficulty;

  /// Star rating from 1 to 5, or 0 when not rated (Feature 6).
  final int rating;
  final bool favorite;
  final int? servings;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// When the user last opened this recipe (Feature 5).
  final DateTime? lastViewedAt;

  /// How many times the user tapped "I cooked this!" (Little Chef Badges).
  /// Updated only by [RecipeRepository.markCooked], never by the edit form.
  final int timesCooked;
  final DateTime? lastCookedAt;

  bool get hasBeenCooked => timesCooked > 0;

  Recipe copyWith({
    String? id,
    String? title,
    List<String>? ingredients,
    List<String>? instructions,
    List<String>? photos,
    RecipeCategory? category,
    Difficulty? difficulty,
    int? rating,
    bool? favorite,
    int? servings,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastViewedAt,
    int? timesCooked,
    DateTime? lastCookedAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      photos: photos ?? this.photos,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      rating: rating ?? this.rating,
      favorite: favorite ?? this.favorite,
      servings: servings ?? this.servings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastViewedAt: lastViewedAt ?? this.lastViewedAt,
      timesCooked: timesCooked ?? this.timesCooked,
      lastCookedAt: lastCookedAt ?? this.lastCookedAt,
    );
  }

  /// Fields written to Firestore by the add/edit form. Timestamps and the
  /// cooked counter are handled by the repository, so editing a recipe
  /// never resets them.
  Map<String, dynamic> toMap() => {
    'title': title.trim(),
    'titleLower': title.trim().toLowerCase(),
    'ingredients': ingredients,
    'instructions': instructions,
    'photos': photos,
    'category': category?.name,
    'difficulty': difficulty?.name,
    'rating': rating.clamp(0, 5),
    'favorite': favorite,
    'servings': servings,
  };

  factory Recipe.fromMap(String id, Map<String, dynamic> map) {
    List<String> strings(Object? v) =>
        v is List ? v.whereType<String>().toList() : const [];
    DateTime? time(Object? v) => v is Timestamp
        ? v.toDate()
        : v is DateTime
        ? v
        : null;

    return Recipe(
      id: id,
      title: (map['title'] as String?) ?? 'Untitled recipe',
      ingredients: strings(map['ingredients']),
      instructions: strings(map['instructions']),
      photos: strings(map['photos']),
      category: RecipeCategory.fromName(map['category']),
      difficulty: Difficulty.fromName(map['difficulty']),
      rating: map['rating'] is num
          ? (map['rating'] as num).round().clamp(0, 5)
          : 0,
      favorite: map['favorite'] == true,
      servings: map['servings'] is num
          ? (map['servings'] as num).round()
          : null,
      createdAt: time(map['createdAt']),
      updatedAt: time(map['updatedAt']),
      lastViewedAt: time(map['lastViewedAt']),
      timesCooked: map['timesCooked'] is num
          ? (map['timesCooked'] as num).round().clamp(0, 1 << 30)
          : 0,
      lastCookedAt: time(map['lastCookedAt']),
    );
  }
}
