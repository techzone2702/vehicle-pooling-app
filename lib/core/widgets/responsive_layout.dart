import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Window size classifications aligned with Material 3 adaptive guidelines.
enum ScreenSizeClass { compact, medium, expanded }

/// Helpers for responsive breakpoints, adaptive spacing, and constrained content.
class ResponsiveLayout {
  ResponsiveLayout._();

  static ScreenSizeClass of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppConstants.tabletBreakpoint) {
      return ScreenSizeClass.expanded;
    }
    if (width >= AppConstants.compactBreakpoint) {
      return ScreenSizeClass.medium;
    }
    return ScreenSizeClass.compact;
  }

  static bool isCompact(BuildContext context) =>
      of(context) == ScreenSizeClass.compact;

  static bool isExpanded(BuildContext context) =>
      of(context) == ScreenSizeClass.expanded;

  static double horizontalPadding(BuildContext context) {
    switch (of(context)) {
      case ScreenSizeClass.compact:
        return AppConstants.defaultPadding;
      case ScreenSizeClass.medium:
        return AppConstants.largePadding;
      case ScreenSizeClass.expanded:
        return AppConstants.spaceXl;
    }
  }
}

/// Centers [child] within a maximum width so layouts stay balanced on tablets and desktop.
class ResponsiveContentContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContentContainer({
    super.key,
    required this.child,
    this.maxWidth = AppConstants.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
