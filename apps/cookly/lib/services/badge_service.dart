import 'package:cloud_firestore/cloud_firestore.dart';

/// Saves which Little Chef Badges a user has earned, on their profile
/// document (`users/{uid}.badges = {badgeId: earnedAt}`), so each badge is
/// celebrated once and stays earned on every device.
class BadgeService {
  BadgeService(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection('users').doc(uid);

  /// Live map of earned badge IDs to the time they were earned.
  Stream<Map<String, DateTime>> watchAwarded(String uid) {
    return _user(uid).snapshots().map((doc) {
      final raw = doc.data()?['badges'];
      if (raw is! Map) return <String, DateTime>{};
      return {
        for (final e in raw.entries)
          if (e.key is String)
            e.key as String: e.value is Timestamp
                ? (e.value as Timestamp).toDate()
                : DateTime.now(),
      };
    });
  }

  Future<void> award(String uid, Iterable<String> badgeIds) {
    final now = Timestamp.now();
    return _user(uid).set({
      'badges': {for (final id in badgeIds) id: now},
    }, SetOptions(merge: true));
  }
}
