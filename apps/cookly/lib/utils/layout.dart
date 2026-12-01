import 'package:flutter/widgets.dart';

/// Screen-size breakpoints (Material 3 window size classes) used to adapt
/// the layout so the app fills phones, tablets, laptops and big screens.
class Breakpoints {
  /// Phones: single column, bottom navigation bar.
  static const medium = 600.0;

  /// Tablets in landscape, laptops: side navigation rail, two-column pages.
  static const expanded = 900.0;

  /// Large desktops / TVs: rail shows labels.
  static const large = 1200.0;

  static double widthOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isWide(BuildContext context) => widthOf(context) >= expanded;
}

/// How many recipe cards fit side by side in [width] pixels.
/// One per ~380px, between 1 (phones) and 5 (very wide screens).
int gridColumnsFor(double width, {double minCardWidth = 380}) {
  if (width <= 0) return 1;
  return (width / minCardWidth).floor().clamp(1, 5);
}

/// Lays children out in rows of equal-width columns that fill the
/// available width. Each row is as tall as its tallest card, so text can
/// grow (large font settings) without overflowing.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 12,
    this.minChildWidth = 380,
    this.padding = EdgeInsets.zero,
  });

  final List<Widget> children;
  final double spacing;
  final double minChildWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = gridColumnsFor(
          constraints.maxWidth - padding.horizontal,
          minCardWidth: minChildWidth,
        );
        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += columns) {
          final rowChildren = <Widget>[];
          for (var c = 0; c < columns; c++) {
            if (c > 0) rowChildren.add(SizedBox(width: spacing));
            final i = start + c;
            rowChildren.add(
              Expanded(
                child: i < children.length ? children[i] : const SizedBox(),
              ),
            );
          }
          if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rowChildren,
              ),
            ),
          );
        }
        return ListView(padding: padding, children: rows);
      },
    );
  }
}
