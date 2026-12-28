import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_sp.dart';
import 'package:plex/plex_theme/plex_theme_data.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_utils/plex_material.dart';

export 'package:plex/plex_theme/plex_brand_config.dart';
export 'package:plex/plex_theme/plex_color_tokens.dart';
export 'package:plex/plex_theme/plex_theme_data.dart';

///This class will hold theme related information
class PlexTheme {

  PlexTheme._();

  static Color selectionColor = const Color(0xFFACCEF7);
  static var navigationTagColor = Colors.lightGreen;
  static var navigationTagTextColor = Colors.black;
  static var inputErrorColor = const Color(0xFFba1a1a);
  static var inputBackgroundColor = const Color(0xFFba1a1a);

  static ThemeData? appTheme;
  static TextTheme? appTextTheme;

  ///Check theme is Material 3 or not
  static bool isMaterial3() {
    return PlexSp.instance.getBool("UseMaterial3") ?? true;
  }

  ///Set theme to material 3
  static void setMaterial3(bool value) {
    PlexSp.instance.setBool("UseMaterial3", value);
  }

  ///Check theme is dark or light
  static bool isDarkMode(BuildContext context) {
    var brightnessMode = getBrightnessMode();
    if (brightnessMode == ThemeMode.system) {
      brightnessMode =
          MediaQuery.of(context).platformBrightness == Brightness.light
              ? ThemeMode.light
              : ThemeMode.dark;
    }
    return brightnessMode == ThemeMode.dark;
  }

  ///Check theme is brightness
  static ThemeMode getBrightnessMode() {
    var themeMode = PlexSp.instance.getInt("UseBrightnessMode") ?? 0;
    return themeMode == 0
        ? ThemeMode.system
        : themeMode == 1
            ? ThemeMode.light
            : ThemeMode.dark;
  }

  ///Set theme brightness
  static void setBrightnessMode(ThemeMode value) {
    PlexSp.instance.setInt(
        "UseBrightnessMode",
        value == ThemeMode.system
            ? 0
            : value == ThemeMode.light
                ? 1
                : 2);
  }

  ///Initial theme data for the app
  static ThemeData getActiveTheme(BuildContext context) => getThemeByBrightness(
      isDarkMode(context) ? Brightness.dark : Brightness.light);

  static TextTheme getTextTheme(BuildContext context) =>
      getActiveTheme(context).textTheme;

  static ThemeData getThemeByBrightness(Brightness brightness) {
    var colorSchemeSeed = brightness == Brightness.dark
        ? PlexApp.app.themeFromColor
        : PlexApp.app.themeFromImage == null
            ? PlexApp.app.themeFromColor
            : null;
    var colorScheme = brightness == Brightness.dark
        ? null
        : PlexApp.app.themeFromImage == null
            ? null
            : PlexApp.app.imageColorScheme;
    Color? textColor = Brightness.dark == brightness ? Colors.white : null;
    final PlexThemeData plexTheme = PlexThemeData.resolve(
      brightness: brightness,
      seed: colorSchemeSeed ?? PlexApp.app.themeFromColor,
      colorScheme: colorScheme,
    );

    if (PlexTheme.appTheme != null) {
      return PlexTheme.appTheme!.copyWith(
        extensions: <ThemeExtension<PlexThemeData>>[plexTheme],
      );
    }

    return ThemeData(
      colorSchemeSeed: colorSchemeSeed,
      colorScheme: colorScheme,
      useMaterial3: isMaterial3(),
      fontFamily: "Roboto",
      extensions: <ThemeExtension<PlexThemeData>>[plexTheme],
      navigationBarTheme: NavigationBarThemeData(
          labelTextStyle: const TextStyle(fontSize: PlexFontSize.smallest).getState()),
      brightness: brightness,
      textTheme: PlexTheme.appTextTheme?.copyWith(
        displayLarge: TextStyle(color: textColor),
        displayMedium: TextStyle(color: textColor),
        displaySmall: TextStyle(color: textColor),
        headlineLarge: TextStyle(color: textColor),
        headlineMedium: TextStyle(color: textColor),
        headlineSmall: TextStyle(color: textColor),
        titleLarge: TextStyle(color: textColor),
        titleMedium: TextStyle(color: textColor),
        titleSmall: TextStyle(color: textColor),
        labelLarge: TextStyle(color: textColor),
        labelMedium: TextStyle(color: textColor),
        labelSmall: TextStyle(color: textColor),
        bodyMedium: TextStyle(color: textColor),
        bodyLarge: TextStyle(color: textColor),
        bodySmall: TextStyle(color: textColor),
      ),
    );
  }

  static Color randomColor() {
    var colorLimit = 225;
    return ColorScheme.fromSeed(
            seedColor: Color.fromARGB(255, Random().nextInt(colorLimit),
                Random().nextInt(colorLimit), Random().nextInt(colorLimit)))
        .primary;
  }
}
