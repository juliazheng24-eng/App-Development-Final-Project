import 'package:cloud_firestore/cloud_firestore.dart';

/// Meal category a recipe belongs to (Feature 2).
enum RecipeCategory {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  snack('Snack'),
  drinks('Drinks');

  const RecipeCategory(this.label);
  final String label;

  static RecipeCategory fromName(Object? name) => RecipeCategory.values
      .firstWhere((c) => c.name == name, orElse: () => RecipeCategory.dinner);
}

/// How hard a recipe is to cook (Feature 6).
enum Difficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  const Difficulty(this.label);
  final String label;

  static Difficulty fromName(Object? name) => Difficulty.values.firstWhere(
    (d) => d.name == name,
    orElse: () => Difficulty.easy,
  );
}

/// Optional nutrition facts, per serving.
class Nutrition {
  const Nutrition({this.calories, this.protein, this.carbs, this.fat});

  final int? calories;
  final double? protein;
  final double? carbs;
  final double? fat;

  bool get isEmpty =>
      calories == null && protein == null && carbs == null && fat == null;

  Map<String, dynamic> toMap() => {
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
  };

  factory Nutrition.fromMap(Object? raw) {
    if (raw is! Map) return const Nutrition();
    double? asDouble(Object? v) => v is num ? v.toDouble() : null;
    return Nutrition(
      calories: raw['calories'] is num
          ? (raw['calories'] as num).round()
          : null,
      protein: asDouble(raw['protein']),
      carbs: asDouble(raw['carbs']),
      fat: asDouble(raw['fat']),
    );
  }
}

/// A recipe saved by one user. Stored at users/{uid}/recipes/{id}.
class Recipe {
  const Recipe({
    this.id = '',
    required this.title,
    this.ingredients = const [],
    this.instructions = const [],
    this.photos = const [],
    this.category = RecipeCategory.dinner,
    this.difficulty = Difficulty.easy,
    this.rating = 0,
    this.favorite = false,
    this.servings,
    this.nutrition = const Nutrition(),
    this.createdAt,
    this.updatedAt,
    this.lastViewedAt,
  });

  /// Max number of photos per recipe (photos are stored in the document).
  static const maxPhotos = 4;

  final String id;
  final String title;
  final List<String> ingredients;
  final List<String> instructions;

  /// Compressed JPEG photos, base64-encoded.
  final List<String> photos;
  final RecipeCategory category;
  final Difficulty difficulty;

  /// Star rating from 0 (unrated) to 5 (Feature 6).
  final int rating;
  final bool favorite;
  final int? servings;
  final Nutrition nutrition;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// When the user last opened this recipe (Feature 5).
  final DateTime? lastViewedAt;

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
    Nutrition? nutrition,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastViewedAt,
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
      nutrition: nutrition ?? this.nutrition,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastViewedAt: lastViewedAt ?? this.lastViewedAt,
    );
  }

  /// Fields written to Firestore (timestamps are handled by the repository).
  Map<String, dynamic> toMap() => {
    'title': title.trim(),
    'titleLower': title.trim().toLowerCase(),
    'ingredients': ingredients,
    'instructions': instructions,
    'photos': photos,
    'category': category.name,
    'difficulty': difficulty.name,
    'rating': rating.clamp(0, 5),
    'favorite': favorite,
    'servings': servings,
    'nutrition': nutrition.toMap(),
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
      nutrition: Nutrition.fromMap(map['nutrition']),
      createdAt: time(map['createdAt']),
      updatedAt: time(map['updatedAt']),
      lastViewedAt: time(map['lastViewedAt']),
    );
  }
}
