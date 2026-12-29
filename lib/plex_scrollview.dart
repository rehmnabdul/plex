import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// This [PlexScrollBehavior] lets touch, mouse, and trackpad gestures work.
class PlexScrollBehavior extends MaterialScrollBehavior {
  const PlexScrollBehavior({this.showScrollbar = true, this.scrollPhysics});

  final bool showScrollbar;
  final ScrollPhysics? scrollPhysics;

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return !showScrollbar
        ? child
        : super.buildScrollbar(context, child, details);
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return scrollPhysics != null
        ? scrollPhysics!
        : super.getScrollPhysics(context);
  }
}
