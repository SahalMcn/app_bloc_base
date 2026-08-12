import 'package:flutter/material.dart';

class SmoothScrollBehavior extends MaterialScrollBehavior {
  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) {
    // Keeps native platform scrollbars predictable
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    // Ensures iOS gets authentic physics, Android gets crisp clamping
    switch (getPlatform(context)) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics());
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      default:
        return const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics());
    }
  }
}
