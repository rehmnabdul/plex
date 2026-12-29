import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plex/plex_compat/plex_fs.dart';
import 'package:plex/plex_utils/plex_utils.dart';

void main() {
  test('getPlatform maps the current Flutter target', () {
    if (kIsWeb) {
      expect(getPlatform(), PlexPlatform.web);
      return;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        expect(getPlatform(), PlexPlatform.android);
      case TargetPlatform.iOS:
        expect(getPlatform(), PlexPlatform.iOS);
      case TargetPlatform.fuchsia:
        expect(getPlatform(), PlexPlatform.fuchsia);
      case TargetPlatform.linux:
        expect(getPlatform(), PlexPlatform.linux);
      case TargetPlatform.macOS:
        expect(getPlatform(), PlexPlatform.macOS);
      case TargetPlatform.windows:
        expect(getPlatform(), PlexPlatform.windows);
    }
  });

  test('plexAbsolutePath returns a usable path on the current platform', () {
    const String input = 'report.xlsx';
    final String resolved = plexAbsolutePath(input);
    expect(resolved, isNotEmpty);
    if (kIsWeb) {
      expect(resolved, input);
    } else {
      expect(resolved.endsWith(input), isTrue);
    }
  });
}
