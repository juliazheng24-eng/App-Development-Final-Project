import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Light/dark mode (Feature 7). The choice is saved on the user's profile
/// document, so it follows them to every device in real time.
class ThemeController extends ChangeNotifier {
  ThemeController(this._firestore);

  final FirebaseFirestore _firestore;
  ThemeMode _mode = ThemeMode.system;
  String? _uid;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  ThemeMode get mode => _mode;

  static ThemeMode parse(Object? value) => ThemeMode.values.firstWhere(
    (m) => m.name == value,
    orElse: () => ThemeMode.system,
  );

  /// Start following the signed-in user's saved preference (or stop, if null).
  void attachUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    if (uid == null) {
      _setMode(ThemeMode.system);
      return;
    }
    _sub = _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen(
          (doc) => _setMode(parse(doc.data()?['themeMode'])),
          onError: (Object e) => debugPrint('Theme sync error: $e'),
        );
  }

  Future<void> setMode(ThemeMode mode) async {
    _setMode(mode);
    final uid = _uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).set({
      'themeMode': mode.name,
    }, SetOptions(merge: true));
  }

  void _setMode(ThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
