import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:plex/plex_sp.dart';

/// Disables Plex widget animations for the current app.
void disablePlexAnimations() {
  PlexSp.instance.setBool("plex_animations", false);
}

/// Enables Plex widget animations for the current app.
void enablePlexAnimations() {
  PlexSp.instance.setBool("plex_animations", true);
}

/// Returns whether Plex widget animations are enabled.
bool isPlexAnimationsEnable() {
  if (!PlexSp.instance.hasKey('plex_animations')) return true;
  return PlexSp.instance.getBool("plex_animations") ?? true;
}

/// Animation helpers for Plex widgets.
extension WidgetsUtils on Widget {
  Widget scaleAnim({int durationMillis = 500, bool repeat = false}) {
    return isPlexAnimationsEnable()
        ? animate(
            onPlay: (controller) {
              if (repeat) controller.repeat(reverse: true);
            },
          ).scale(duration: Duration(milliseconds: durationMillis))
        : this;
  }

  Widget scaleAnim2({int durationMillis = 500, bool repeat = false}) {
    return isPlexAnimationsEnable()
        ? animate(
            onPlay: (controller) {
              if (repeat) controller.repeat(reverse: true);
            },
          ).flip(duration: Duration(milliseconds: durationMillis))
        : this;
  }
}
