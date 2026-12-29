import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Host platform reported by [getPlatform].
enum PlexPlatform { web, android, iOS, fuchsia, linux, macOS, windows, unknown }

/// Returns the current host platform without importing `dart:io`.
PlexPlatform getPlatform() {
  if (kIsWeb) {
    return PlexPlatform.web;
  }
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return PlexPlatform.android;
    case TargetPlatform.iOS:
      return PlexPlatform.iOS;
    case TargetPlatform.fuchsia:
      return PlexPlatform.fuchsia;
    case TargetPlatform.linux:
      return PlexPlatform.linux;
    case TargetPlatform.macOS:
      return PlexPlatform.macOS;
    case TargetPlatform.windows:
      return PlexPlatform.windows;
  }
}

/// Returns true when the viewport is at least 1300 logical pixels wide.
bool isExtLargeScreen(BuildContext context) {
  // return _widthRatio >= 1300;
  return MediaQuery.of(context).size.width >= 1300;
}

/// Returns true when the viewport is between 900 and 1300 logical pixels wide.
bool isLargeScreen(BuildContext context) {
  // return _widthRatio >= 900 && _widthRatio < 1300;
  return MediaQuery.of(context).size.width >= 900 &&
      MediaQuery.of(context).size.width < 1300;
}

/// Returns true when the viewport is between 600 and 900 logical pixels wide.
bool isMediumScreen(BuildContext context) {
  // return _widthRatio >= 600 && _widthRatio < 900;
  return MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 900;
}

/// Returns true when the viewport is narrower than 600 logical pixels.
bool isSmallScreen(BuildContext context) {
  // return _widthRatio < 600;
  return MediaQuery.of(context).size.width < 600;
}
