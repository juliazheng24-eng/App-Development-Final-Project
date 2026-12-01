import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../badges/badges.dart';
import '../services/badge_service.dart';
import '../widgets/badge_celebration.dart';
import 'home_shell.dart';

/// Watches the user's recipes and awards Little Chef Badges as soon as a
/// milestone is reached: the badge is saved to the profile and the
/// celebration pops up once.
///
/// Also provides the saved badges (`AwardedBadges`) to the Profile tab.
class BadgeWatcher extends StatefulWidget {
  const BadgeWatcher({super.key, required this.child});

  final Widget child;

  @override
  State<BadgeWatcher> createState() => _BadgeWatcherState();
}

/// Badge IDs the user has earned, with the time each was earned.
/// `null` while still loading.
class AwardedBadges {
  const AwardedBadges(this.earnedAt);
  final Map<String, DateTime>? earnedAt;
}

class _BadgeWatcherState extends State<BadgeWatcher> {
  StreamSubscription<Map<String, DateTime>>? _sub;
  Map<String, DateTime>? _awarded;
  final _inFlight = <String>{};
  String? _uid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.read<User>().uid;
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = context.read<BadgeService>().watchAwarded(uid).listen((awarded) {
      setState(() => _awarded = awarded);
      _check();
    }, onError: (Object e) => debugPrint('Badge sync error: $e'));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _check() {
    final awarded = _awarded;
    final state = context.read<RecipesState>();
    final uid = _uid;
    // Wait until both the saved badges and the recipes have loaded, so we
    // never celebrate something the user already earned.
    if (awarded == null ||
        state.loading ||
        state.error != null ||
        uid == null) {
      return;
    }
    final fresh = newlyEarnedBadges(state.recipes, {
      ...awarded.keys,
      ..._inFlight,
    });
    if (fresh.isEmpty) return;
    final ids = fresh.map((b) => b.id).toList();
    _inFlight.addAll(ids);
    context
        .read<BadgeService>()
        .award(uid, ids)
        .then((_) {
          if (mounted) showBadgeCelebration(context, fresh);
        })
        .catchError((Object e) {
          _inFlight.removeAll(ids); // try again on the next change
          debugPrint('Could not save badges: $e');
        });
  }

  @override
  Widget build(BuildContext context) {
    // Re-check whenever the recipes change.
    context.watch<RecipesState>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
    return Provider<AwardedBadges>.value(
      value: AwardedBadges(_awarded),
      child: widget.child,
    );
  }
}
