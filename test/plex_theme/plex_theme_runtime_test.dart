import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_sp.dart';
import 'package:plex/plex_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

PlexApp _buildApp({
  Color themeFromColor = const Color(0xFF007AD7),
  PlexBrandConfig? brandConfig,
  String? initialThemePresetId,
}) {
  return PlexApp(
    themeFromColor: themeFromColor,
    brandConfig: brandConfig,
    initialThemePresetId: initialThemePresetId,
    appInfo: PlexAppInfo(
      title: 'Theme Test',
      appLogo: const SizedBox.shrink(),
      initialRoute: '/home',
    ),
    dashboardConfig: PlexDashboardConfig(
      dashboardScreens: <PlexRoute>[
        PlexRoute(
          route: '/home',
          title: 'Home',
          screen: (BuildContext context, {dynamic data}) =>
              const SizedBox.shrink(),
        ),
      ],
    ),
  );
}

Future<void> _initPrefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  PlexSp.instance.resetForTest();
  await PlexSp.instance.initialize();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await _initPrefs();
    PlexTheme.appTheme = null;
    PlexTheme.appTextTheme = null;
    PlexTheme.bindRebuild(null);
    _buildApp(themeFromColor: const Color(0xFF26A9E1));
  });

  test('persists preset, seed, density, and brightness', () async {
    await PlexTheme.setThemePreset('emerald', notify: false);
    expect(PlexTheme.getThemePresetId(), 'emerald');
    expect(PlexTheme.getActiveSeed(), PlexThemePresets.emerald.seed);
    expect(PlexSp.instance.getString(PlexTheme.themePresetKey), 'emerald');

    const Color custom = Color(0xFF112233);
    await PlexTheme.setSeedColor(custom, notify: false);
    expect(PlexTheme.getThemePresetId(), PlexThemePresets.customId);
    expect(PlexTheme.getActiveSeed(), custom);
    expect(PlexSp.instance.getInt(PlexTheme.themeSeedKey), custom.toARGB32());

    await PlexTheme.setDensity(PlexDensity.compact, notify: false);
    expect(PlexTheme.getDensity(), PlexDensity.compact);
    expect(PlexSp.instance.getInt(PlexTheme.densityKey), 1);

    await PlexTheme.setDensity(PlexDensity.comfortable, notify: false);
    expect(PlexTheme.getDensity(), PlexDensity.comfortable);
    expect(PlexSp.instance.getInt(PlexTheme.densityKey), 2);

    await PlexTheme.setDensity(PlexDensity.standard, notify: false);
    expect(PlexTheme.getDensity(), PlexDensity.standard);
    expect(PlexSp.instance.getInt(PlexTheme.densityKey), 0);

    PlexTheme.setBrightnessMode(ThemeMode.system);
    expect(PlexTheme.getBrightnessMode(), ThemeMode.system);
    PlexTheme.setBrightnessMode(ThemeMode.dark);
    expect(PlexTheme.getBrightnessMode(), ThemeMode.dark);
    PlexTheme.setBrightnessMode(ThemeMode.light);
    expect(PlexTheme.getBrightnessMode(), ThemeMode.light);
  });

  test('falls back to themeFromColor when no preset or seed is stored', () {
    expect(PlexTheme.getThemePresetId(), isNull);
    expect(PlexTheme.getActiveSeed(), const Color(0xFF26A9E1));
  });

  test('stored density 0 stays the loosest standard layout', () async {
    await _initPrefs(<String, Object>{PlexTheme.densityKey: 0});
    _buildApp(themeFromColor: const Color(0xFF26A9E1));

    expect(PlexTheme.getDensity(), PlexDensity.standard);
    expect(
      PlexTheme.getThemeByBrightness(Brightness.light).visualDensity,
      VisualDensity.standard,
    );
  });

  test(
    'comfortable density maps to Flutter VisualDensity.comfortable',
    () async {
      await PlexTheme.setDensity(PlexDensity.comfortable, notify: false);

      final ThemeData theme = PlexTheme.getThemeByBrightness(Brightness.light);
      expect(PlexTheme.getDensity(), PlexDensity.comfortable);
      expect(
        theme.extension<PlexThemeData>()!.density,
        PlexDensity.comfortable,
      );
      expect(theme.visualDensity, VisualDensity.comfortable);
    },
  );

  test(
    'getThemeByBrightness attaches PlexThemeData and applies density',
    () async {
      await PlexTheme.setThemePreset('indigo', notify: false);
      await PlexTheme.setDensity(PlexDensity.compact, notify: false);

      final ThemeData theme = PlexTheme.getThemeByBrightness(Brightness.light);
      final PlexThemeData? plexTheme = theme.extension<PlexThemeData>();

      expect(plexTheme, isNotNull);
      expect(plexTheme!.colors.brandPrimary, PlexThemePresets.indigo.seed);
      expect(plexTheme.density, PlexDensity.compact);
      expect(theme.visualDensity, VisualDensity.compact);
      expect(theme.colorScheme.primary, isNotNull);
    },
  );

  test('app brand overlay is used when no preset is active', () {
    _buildApp(
      themeFromColor: const Color(0xFF26A9E1),
      brandConfig: const PlexBrandConfig(
        brandPrimary: Color(0xFF0F766E),
        fontFamily: 'Roboto',
        density: PlexDensity.compact,
      ),
    );

    final PlexBrandConfig brand = PlexTheme.resolveBrandConfig();
    expect(brand.brandPrimary, const Color(0xFF0F766E));
    expect(PlexTheme.getDensity(), PlexDensity.compact);

    final ThemeData theme = PlexTheme.getThemeByBrightness(Brightness.dark);
    expect(
      theme.extension<PlexThemeData>()!.colors.brandPrimary,
      const Color(0xFF0F766E),
    );
    expect(theme.visualDensity, VisualDensity.compact);
  });

  test(
    'getThemeByBrightness always uses Material 3 even if UseMaterial3 is false',
    () async {
      await _initPrefs(<String, Object>{'UseMaterial3': false});
      _buildApp(themeFromColor: const Color(0xFF26A9E1));

      final ThemeData generated = PlexTheme.getThemeByBrightness(
        Brightness.light,
      );
      expect(generated.useMaterial3, isTrue);

      PlexTheme.appTheme = ThemeData(useMaterial3: false);
      final ThemeData custom = PlexTheme.getThemeByBrightness(Brightness.dark);
      expect(custom.useMaterial3, isTrue);
    },
  );

  test('appTextTheme keeps font styles and only recolors in dark mode', () {
    PlexTheme.appTextTheme = const TextTheme(
      bodyMedium: TextStyle(
        fontFamily: 'Outfit',
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );

    final ThemeData light = PlexTheme.getThemeByBrightness(Brightness.light);
    expect(light.textTheme.bodyMedium?.fontFamily, 'Outfit');
    expect(light.textTheme.bodyMedium?.fontSize, 16);
    expect(light.textTheme.bodyMedium?.fontWeight, FontWeight.w500);

    final ThemeData dark = PlexTheme.getThemeByBrightness(Brightness.dark);
    expect(dark.textTheme.bodyMedium?.fontFamily, 'Outfit');
    expect(dark.textTheme.bodyMedium?.fontSize, 16);
    expect(dark.textTheme.bodyMedium?.color, Colors.white);
  });
}
