import 'package:flutter/material.dart';

/// App layout breakpoints (Material-ish: compact / medium / expanded).
abstract final class Breakpoints {
  static const double compact = 600;
  static const double medium = 900;
  static const double expanded = 1200;
}

/// Shared sizing helpers for phone → tablet → desktop widths.
abstract final class Responsive {
  static Size sizeOf(BuildContext context) => MediaQuery.sizeOf(context);

  static double widthOf(BuildContext context) => sizeOf(context).width;

  static bool isCompact(BuildContext context) =>
      widthOf(context) < Breakpoints.compact;

  static bool isMedium(BuildContext context) {
    final w = widthOf(context);
    return w >= Breakpoints.compact && w < Breakpoints.medium;
  }

  static bool isExpanded(BuildContext context) =>
      widthOf(context) >= Breakpoints.medium;

  /// Listing grid columns: 2 phone / 3 tablet / 4 desktop.
  static int listingColumns(BuildContext context) {
    final w = widthOf(context);
    if (w >= Breakpoints.expanded) return 4;
    if (w >= Breakpoints.compact) return 3;
    return 2;
  }

  /// Horizontal page padding that grows slightly on wider screens.
  static EdgeInsets pagePadding(
    BuildContext context, {
    double bottom = 24,
    double top = 8,
  }) {
    final w = widthOf(context);
    final horizontal = w >= Breakpoints.medium
        ? 32.0
        : w >= Breakpoints.compact
            ? 24.0
            : 16.0;
    return EdgeInsets.fromLTRB(horizontal, top, horizontal, bottom);
  }

  /// Max content width for forms / detail reading panes.
  static double formMaxWidth(BuildContext context) =>
      isExpanded(context) ? 720 : 640;

  /// Max content width for browse / admin lists.
  static double contentMaxWidth(BuildContext context) {
    final w = widthOf(context);
    if (w >= Breakpoints.expanded) return 1100;
    if (w >= Breakpoints.medium) return 900;
    return double.infinity;
  }

  static double listingAspectRatio(BuildContext context) {
    final cols = listingColumns(context);
    if (cols >= 4) return 0.78;
    if (cols == 3) return 0.72;
    return 0.68;
  }
}

/// Centers [child] and caps width so content doesn’t stretch on large screens.
class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final capped = maxWidth ?? Responsive.contentMaxWidth(context);
    final pad = padding ?? Responsive.pagePadding(context);

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: capped),
        child: Padding(padding: pad, child: child),
      ),
    );
  }
}
