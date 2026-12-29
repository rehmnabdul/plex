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
    _buildApp();
  });

  test('built-in catalog contains the eight named presets', () {
    expect(PlexThemePresets.builtIn, hasLength(8));
    expect(
      PlexThemePresets.builtIn.map((PlexThemePreset p) => p.id),
      containsAll(<String>[
        'plex',
        'cyan',
        'indigo',
        'emerald',
        'amber',
        'rose',
        'slate',
        'contrast',
      ]),
    );
  });

  test('each built-in preset resolves brandPrimary from its seed', () {
    for (final PlexThemePreset preset in PlexThemePresets.builtIn) {
      final tokens = PlexColorTokens.resolve(
        brightness: Brightness.light,
        seed: preset.seed,
        brand: preset.brand,
      );
      expect(tokens.brandPrimary, preset.brand.brandPrimary ?? preset.seed);
      expect(tokens.surfacePage, const Color(0xFFF5F7FA));

      final dark = PlexColorTokens.resolve(
        brightness: Brightness.dark,
        seed: preset.seed,
        brand: preset.brand,
      );
      expect(dark.surfacePage, plexDarkSurfacePage);
      expect(dark.surfaceCard, plexDarkSurfaceCard);
    }
  });

  test('brand overlay wins over seed for brandPrimary', () {
    const Color seed = Color(0xFF26A9E1);
    const Color brandPrimary = Color(0xFF111827);
    final tokens = PlexColorTokens.resolve(
      brightness: Brightness.light,
      seed: seed,
      brand: const PlexBrandConfig(brandPrimary: brandPrimary),
    );
    expect(tokens.brandPrimary, brandPrimary);
  });

  test('byId returns null for unknown and custom ids', () {
    expect(PlexThemePresets.byId(null), isNull);
    expect(PlexThemePresets.byId(PlexThemePresets.customId), isNull);
    expect(PlexThemePresets.byId('missing'), isNull);
    expect(PlexThemePresets.byId('cyan')?.name, 'Cyan');
  });
}
