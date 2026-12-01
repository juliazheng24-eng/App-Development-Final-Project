import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../badges/badges.dart';
import '../theme/app_theme.dart';
import 'cookly_logo.dart';

/// How long the celebration stays on screen.
const badgeCelebrationDuration = Duration(milliseconds: 3600);

/// Pops up the Cookly logo with confetti and the new badge(s) for a few
/// seconds over everything else. Tap anywhere on it to close it early.
void showBadgeCelebration(BuildContext context, List<ChefBadge> badges) {
  if (badges.isEmpty) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  final first = badges.first;
  final more = badges.length - 1;
  SemanticsService.sendAnnouncement(
    View.of(context),
    'Badge unlocked: ${first.name}. ${first.description}.'
    '${more > 0 ? ' Plus $more more.' : ''}',
    Directionality.of(context),
  );

  late OverlayEntry entry;
  var removed = false;
  void remove() {
    if (removed) return;
    removed = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (_) => BadgeCelebration(badges: badges, onDone: remove),
  );
  overlay.insert(entry);
}

class BadgeCelebration extends StatefulWidget {
  const BadgeCelebration({
    super.key,
    required this.badges,
    required this.onDone,
  });

  final List<ChefBadge> badges;
  final VoidCallback onDone;

  @override
  State<BadgeCelebration> createState() => _BadgeCelebrationState();
}

class _BadgeCelebrationState extends State<BadgeCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: badgeCelebrationDuration,
  );
  late final List<_Confetti> _confetti = _Confetti.burst(90);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(badgeCelebrationDuration, widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final theme = Theme.of(context);
    final first = widget.badges.first;
    final more = widget.badges.length - 1;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        // Fade in quickly, hold, fade out at the end.
        final opacity = t < 0.08
            ? t / 0.08
            : t > 0.85
            ? (1 - t) / 0.15
            : 1.0;
        // Bouncy pop for the card.
        final pop = reduceMotion
            ? 1.0
            : Curves.elasticOut.transform((t / 0.3).clamp(0.0, 1.0));

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onDone,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.18),
                  ),
                ),
                if (!reduceMotion)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _ConfettiPainter(_confetti, t),
                      ),
                    ),
                  ),
                Center(
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * pop,
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      label: 'Badge unlocked: ${first.name}',
                      child: Material(
                        color: theme.colorScheme.surface,
                        elevation: 12,
                        shadowColor: Colors.black38,
                        borderRadius: BorderRadius.circular(28),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 300),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Transform.rotate(
                                  angle: reduceMotion
                                      ? 0
                                      : math.sin(t * math.pi * 6) *
                                            0.12 *
                                            (1 - t),
                                  child: const CooklyLogo(size: 84),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Badge unlocked!',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${first.emoji}  ${first.name}',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  first.description,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (more > 0) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    '+ $more more badge${more == 1 ? '' : 's'} '
                                    'in your Profile',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Confetti {
  _Confetti(
    this.x,
    this.delay,
    this.speed,
    this.drift,
    this.spin,
    this.color,
    this.size,
    this.isCircle,
  );

  final double x, delay, speed, drift, spin, size;
  final Color color;
  final bool isCircle;

  static const _colors = [
    CooklyColors.matcha,
    CooklyColors.matchaDeep,
    CooklyColors.matchaSoft,
    CooklyColors.star,
    Color(0xFFD9776B),
    Color(0xFFF3E3C3),
  ];

  static List<_Confetti> burst(int count) {
    final rnd = math.Random(7);
    return List.generate(count, (i) {
      return _Confetti(
        rnd.nextDouble(),
        rnd.nextDouble() * 0.25,
        0.7 + rnd.nextDouble() * 0.6,
        (rnd.nextDouble() - 0.5) * 0.12,
        (rnd.nextDouble() - 0.5) * 12,
        _colors[i % _colors.length],
        5 + rnd.nextDouble() * 6,
        rnd.nextBool(),
      );
    });
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);

  final List<_Confetti> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final y = -20 + local * p.speed * (size.height + 40);
      final x = (p.x + math.sin(local * math.pi * 3) * p.drift) * size.width;
      paint.color = p.color;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(local * p.spin);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.45,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
