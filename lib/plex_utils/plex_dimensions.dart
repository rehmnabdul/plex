import 'package:cupertino_ui/cupertino_ui.dart';

/// Shared spacing constants used across Plex widgets.
class PlexDim {
  PlexDim._();
  static const _adjustment = 0;
  static const zero = 0.0 + _adjustment;
  static const half = 0.5 + _adjustment;
  static const mini = 2.0 + _adjustment;
  static const smallest = 4.0 + _adjustment;
  static const small = 8.0 + _adjustment;
  static const medium = 16.0 + _adjustment;
  static const large = 32.0 + _adjustment;
  static const extraLarge = 64.0 + _adjustment;

  /// 4px-grid steps that were missing from the original scale.
  /// Existing fields above keep their historic values.
  static const smallMedium = 12.0 + _adjustment;
  static const mediumPlus = 20.0 + _adjustment;
  static const largeMinus = 24.0 + _adjustment;
  static const largePlus = 40.0 + _adjustment;
  static const extraLargeMinus = 48.0 + _adjustment;
  static const huge = 80.0 + _adjustment;
  static const extraHuge = 96.0 + _adjustment;
}

/// Shared font-size constants used across Plex widgets.
class PlexFontSize {
  PlexFontSize._();
  static const _adjustment = 0;
  static const smallest = 9.0 + _adjustment;
  static const small = 11.5 + _adjustment;
  static const normal = 13.5 + _adjustment;
  static const medium = 15.0 + _adjustment;
  static const large = 18.0 + _adjustment;
  static const extraLarge = 24.0 + _adjustment;

  /// Additional type-scale steps. Existing fields above keep historic values.
  static const caption = 12.0 + _adjustment;
  static const body = 14.0 + _adjustment;
  static const bodyLarge = 16.0 + _adjustment;
  static const title = 20.0 + _adjustment;
  static const displaySmall = 30.0 + _adjustment;
  static const displayMedium = 38.0 + _adjustment;
  static const displayLarge = 48.0 + _adjustment;
  static const displayExtraLarge = 60.0 + _adjustment;
}

/// Corner radii (px).
class PlexRadius {
  PlexRadius._();
  static const xs = 4.0;
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;
  static const xxl = 24.0;
  static const pill = 999.0;
}

Widget space(double value) => SizedBox(width: value, height: value);

Widget spaceMini() => const SizedBox(width: PlexDim.mini, height: PlexDim.mini);

Widget spaceSmallest() =>
    const SizedBox(width: PlexDim.smallest, height: PlexDim.smallest);

Widget spaceSmall() =>
    const SizedBox(width: PlexDim.small, height: PlexDim.small);

Widget spaceMedium() =>
    const SizedBox(width: PlexDim.medium, height: PlexDim.medium);
