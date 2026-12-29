import 'package:material_ui/material_ui.dart';

const double narrowScreenWidthThreshold = 450;
const double mediumWidthBreakpoint = 1000;
const double largeWidthBreakpoint = 1500;
const double transitionLength = 500;

/// Material state helpers for [Color].
extension ColorUtils on Color {
  WidgetStateProperty<Color> getMaterialState() =>
      WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return withValues(alpha: 0.5);
        }
        return this;
      });

  MaterialColor getMaterialColor() {
    final int red = (r * 255.0).round().clamp(0, 255);
    final int green = (g * 255.0).round().clamp(0, 255);
    final int blue = (b * 255.0).round().clamp(0, 255);
    final Map<int, Color> shades = {
      50: Color.fromRGBO(red, green, blue, .1),
      100: Color.fromRGBO(red, green, blue, .2),
      200: Color.fromRGBO(red, green, blue, .3),
      300: Color.fromRGBO(red, green, blue, .4),
      400: Color.fromRGBO(red, green, blue, .5),
      500: Color.fromRGBO(red, green, blue, .6),
      600: Color.fromRGBO(red, green, blue, .7),
      700: Color.fromRGBO(red, green, blue, .8),
      800: Color.fromRGBO(red, green, blue, .9),
      900: Color.fromRGBO(red, green, blue, 1),
    };

    return MaterialColor(toARGB32(), shades);
  }
}

/// Material state helpers for numeric widget properties.
extension DoubleUtils on double {
  WidgetStateProperty<double> getMaterialState() =>
      WidgetStateProperty.resolveWith<double>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return 0;
        }
        return this;
      });
}

/// Material state helpers for [TextStyle].
extension TextStyleUtils on TextStyle {
  WidgetStateProperty<TextStyle> getState() =>
      WidgetStateProperty.resolveWith<TextStyle>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return copyWith(color: Colors.grey);
        }
        return this;
      });
}
