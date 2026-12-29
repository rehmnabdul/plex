import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_sp.dart';
import 'package:plex/plex_theme/plex_brand_config.dart';
import 'package:plex/plex_theme/plex_color_tokens.dart';
import 'package:plex/plex_theme/plex_theme_data.dart';
import 'package:plex/plex_theme/plex_theme_preset.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_utils/plex_material.dart';

export 'package:plex/plex_theme/plex_brand_config.dart';
export 'package:plex/plex_theme/plex_color_tokens.dart';
export 'package:plex/plex_theme/plex_theme_data.dart';
export 'package:plex/plex_theme/plex_theme_preset.dart';

///This class will hold theme related information
class PlexTheme {
  PlexTheme._();

  static const String brightnessModeKey = 'UseBrightnessMode';
  static const String themePresetKey = 'UseThemePreset';
  static const String themeSeedKey = 'UseThemeSeed';
  static const String densityKey = 'UseDensity';

  static Color selectionColor = const Color(0xFFACCEF7);
  static var navigationTagColor = Colors.lightGreen;
  static var navigationTagTextColor = Colors.black;
  static var inputErrorColor = const Color(0xFFba1a1a);
  static var inputBackgroundColor = const Color(0xFFba1a1a);

  static ThemeData? appTheme;
  static TextTheme? appTextTheme;

  static VoidCallback? _rebuildDelegate;
  static void Function(ThemeMode mode)? _brightnessDelegate;

  /// Register a rebuild callback from [_PlexAppState].
  static void bindRebuild(VoidCallback? callback) {
    _rebuildDelegate = callback;
  }

  static void bindBrightness(void Function(ThemeMode mode)? callback) {
    _brightnessDelegate = callback;
  }

  /// Persist brightness and ask [PlexApp] to apply it.
  static void applyBrightnessMode(ThemeMode mode) {
    setBrightnessMode(mode);
    _brightnessDelegate?.call(mode);
  }

  static void _notifyThemeChanged() {
    _rebuildDelegate?.call();
  }

  static PlexApp? get _appOrNull {
    try {
      return PlexApp.app;
    } catch (_) {
      return null;
    }
  }

  static List<PlexThemePreset> get themePresets {
    return _appOrNull?.themePresets ?? PlexThemePresets.builtIn;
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
    var themeMode = PlexSp.instance.getInt(brightnessModeKey) ?? 0;
    return themeMode == 0
        ? ThemeMode.system
        : themeMode == 1
        ? ThemeMode.light
        : ThemeMode.dark;
  }

  ///Set theme brightness
  static void setBrightnessMode(ThemeMode value) {
    PlexSp.instance.setInt(
      brightnessModeKey,
      value == ThemeMode.system
          ? 0
          : value == ThemeMode.light
          ? 1
          : 2,
    );
  }

  /// Active preset id, or [PlexThemePresets.customId] for a custom seed.
  static String? getThemePresetId() {
    return PlexSp.instance.getString(themePresetKey) ??
        _appOrNull?.initialThemePresetId;
  }

  static PlexThemePreset? getActivePreset() {
    return PlexThemePresets.byId(getThemePresetId(), presets: themePresets);
  }

  /// Persist [id] and clear any custom seed override.
  static Future<void> setThemePreset(String id, {bool notify = true}) async {
    await PlexSp.instance.setString(themePresetKey, id);
    await PlexSp.instance.setInt(themeSeedKey, null);
    if (notify) _notifyThemeChanged();
  }

  /// Seed currently used to build [ThemeData] and [PlexThemeData].
  static Color getActiveSeed() {
    final int? storedSeed = PlexSp.instance.getInt(themeSeedKey);
    if (storedSeed != null) return Color(storedSeed);
    final PlexThemePreset? preset = getActivePreset();
    if (preset != null) return preset.seed;
    return _appOrNull?.themeFromColor ?? plexDefaultSeedColor;
  }

  /// Persist a custom seed and mark the preset as custom.
  static Future<void> setSeedColor(Color color, {bool notify = true}) async {
    await PlexSp.instance.setInt(themeSeedKey, color.toARGB32());
    await PlexSp.instance.setString(themePresetKey, PlexThemePresets.customId);
    if (notify) _notifyThemeChanged();
  }

  static bool hasRuntimeThemeOverride() {
    return PlexSp.instance.getString(themePresetKey) != null ||
        PlexSp.instance.getInt(themeSeedKey) != null;
  }

  /// Active density: persisted value, then preset, then app brand, then standard.
  ///
  /// Stored values: `0` [PlexDensity.standard], `1` [PlexDensity.compact],
  /// `2` [PlexDensity.comfortable]. Legacy `0` stays the loosest layout.
  static PlexDensity getDensity() {
    final int? stored = PlexSp.instance.getInt(densityKey);
    if (stored == 1) return PlexDensity.compact;
    if (stored == 2) return PlexDensity.comfortable;
    if (stored == 0) return PlexDensity.standard;
    return getActivePreset()?.brand.density ??
        _appOrNull?.brandConfig?.density ??
        PlexDensity.standard;
  }

  static Future<void> setDensity(
    PlexDensity density, {
    bool notify = true,
  }) async {
    await PlexSp.instance.setInt(densityKey, _densityToStored(density));
    if (notify) _notifyThemeChanged();
  }

  static int _densityToStored(PlexDensity density) {
    return switch (density) {
      PlexDensity.compact => 1,
      PlexDensity.comfortable => 2,
      PlexDensity.standard => 0,
    };
  }

  /// Clear persisted preset, seed, density, and brightness.
  static Future<void> resetAppearance({bool notify = true}) async {
    await PlexSp.instance.setString(themePresetKey, null);
    await PlexSp.instance.setInt(themeSeedKey, null);
    await PlexSp.instance.setInt(densityKey, null);
    setBrightnessMode(ThemeMode.system);
    if (notify) {
      _brightnessDelegate?.call(ThemeMode.system);
      _notifyThemeChanged();
    }
  }

  /// Merge app brand, active preset, seed, and density into one config.
  static PlexBrandConfig resolveBrandConfig() {
    final PlexThemePreset? preset = getActivePreset();
    final PlexBrandConfig? appBrand = _appOrNull?.brandConfig;
    final PlexBrandConfig presetBrand =
        preset?.brand ?? const PlexBrandConfig();
    return PlexBrandConfig(
      brandPrimary:
          presetBrand.brandPrimary ?? appBrand?.brandPrimary ?? getActiveSeed(),
      brandInk: presetBrand.brandInk ?? appBrand?.brandInk,
      success: presetBrand.success ?? appBrand?.success,
      warning: presetBrand.warning ?? appBrand?.warning,
      danger: presetBrand.danger ?? appBrand?.danger,
      info: presetBrand.info ?? appBrand?.info,
      fontFamily: presetBrand.fontFamily ?? appBrand?.fontFamily,
      density: getDensity(),
    );
  }

  ///Initial theme data for the app
  static ThemeData getActiveTheme(BuildContext context) => getThemeByBrightness(
    isDarkMode(context) ? Brightness.dark : Brightness.light,
  );

  static TextTheme getTextTheme(BuildContext context) =>
      getActiveTheme(context).textTheme;

  static TextTheme? _resolveTextTheme(Brightness brightness) {
    final TextTheme? base = appTextTheme;
    if (base == null) return null;
    if (brightness != Brightness.dark) return base;
    return base.apply(bodyColor: Colors.white, displayColor: Colors.white);
  }

  /// Rebuild a Material 2 [ThemeData] with Material 3 defaults.
  static ThemeData _ensureMaterial3(ThemeData theme) {
    if (theme.useMaterial3) return theme;
    return ThemeData.from(
      colorScheme: theme.colorScheme,
      textTheme: theme.textTheme,
      useMaterial3: true,
    ).copyWith(visualDensity: theme.visualDensity);
  }

  static ThemeData getThemeByBrightness(Brightness brightness) {
    final PlexApp? app = _appOrNull;
    final Color seed = getActiveSeed();
    final bool useImage =
        app?.themeFromImage != null &&
        !hasRuntimeThemeOverride() &&
        appTheme == null;
    final Color? colorSchemeSeed = useImage ? null : seed;
    final ColorScheme? colorScheme = !useImage
        ? null
        : brightness == Brightness.dark
        ? app!.imageColorSchemeDark
        : app!.imageColorScheme;
    final PlexBrandConfig brand = resolveBrandConfig();
    final PlexThemeData plexTheme = PlexThemeData.resolve(
      brightness: brightness,
      seed: seed,
      colorScheme: colorScheme,
      brand: brand,
    );

    if (appTheme != null) {
      return _ensureMaterial3(appTheme!).copyWith(
        visualDensity: plexTheme.visualDensity,
        extensions: <ThemeExtension<PlexThemeData>>[plexTheme],
      );
    }

    return ThemeData(
      colorSchemeSeed: colorSchemeSeed,
      colorScheme: colorScheme,
      useMaterial3: true,
      fontFamily: plexTheme.fontFamily,
      visualDensity: plexTheme.visualDensity,
      extensions: <ThemeExtension<PlexThemeData>>[plexTheme],
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: const TextStyle(fontSize: PlexFontSize.smallest)
            .getState(),
      ),
      brightness: brightness,
      textTheme: _resolveTextTheme(brightness),
    );
  }

  static Color randomColor() {
    var colorLimit = 225;
    return ColorScheme.fromSeed(
      seedColor: Color.fromARGB(
        255,
        Random().nextInt(colorLimit),
        Random().nextInt(colorLimit),
        Random().nextInt(colorLimit),
      ),
    ).primary;
  }
}
