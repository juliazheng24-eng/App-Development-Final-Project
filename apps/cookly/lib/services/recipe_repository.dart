import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe.dart';

/// Reads and writes one user's recipes at users/{uid}/recipes.
///
/// All reads are live Firestore streams, so changes sync in real time
/// across every device the user is signed in on.
class RecipeRepository {
  RecipeRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _recipes(String uid) =>
      _firestore.collection('users').doc(uid).collection('recipes');

  /// Live list of the user's recipes.
  Stream<List<Recipe>> watchRecipes(String uid) {
    return _recipes(uid).snapshots().map(
      (snap) => snap.docs.map((d) => Recipe.fromMap(d.id, d.data())).toList(),
    );
  }

  /// Live single recipe (null once deleted).
  Stream<Recipe?> watchRecipe(String uid, String id) {
    return _recipes(uid).doc(id).snapshots().map((d) {
      final data = d.data();
      return data == null ? null : Recipe.fromMap(d.id, data);
    });
  }

  Future<String> addRecipe(String uid, Recipe recipe) async {
    final now = Timestamp.now();
    final ref = await _recipes(uid).add({
      ...recipe.toMap(),
      'createdAt': now,
      'updatedAt': now,
      'lastViewedAt': null,
    });
    return ref.id;
  }

  Future<void> updateRecipe(String uid, Recipe recipe) {
    return _recipes(uid)
        .doc(recipe.id)
        .update({...recipe.toMap(), 'updatedAt': Timestamp.now()});
  }

  Future<void> setFavorite(String uid, String id, bool favorite) =>
      _recipes(uid).doc(id).update({'favorite': favorite});

  Future<void> setRating(String uid, String id, int rating) =>
      _recipes(uid).doc(id).update({'rating': rating.clamp(0, 5)});

  /// Records that the recipe was opened (Feature 5: recently viewed).
  Future<void> markViewed(String uid, String id) =>
      _recipes(uid).doc(id).update({'lastViewedAt': Timestamp.now()});

  /// "I cooked this!" — counts toward Little Chef Badges.
  Future<void> markCooked(String uid, String id) => _recipes(uid)
      .doc(id)
      .update({
        'timesCooked': FieldValue.increment(1),
        'lastCookedAt': Timestamp.now(),
      });

  /// Clears the recently viewed history.
  Future<void> clearRecentlyViewed(String uid) async {
    final viewed = await _recipes(uid)
        .where('lastViewedAt', isNull: false)
        .get();
    if (viewed.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in viewed.docs) {
      batch.update(doc.reference, {'lastViewedAt': null});
    }
    await batch.commit();
  }

  Future<void> deleteRecipe(String uid, String id) =>
      _recipes(uid).doc(id).delete();
}
