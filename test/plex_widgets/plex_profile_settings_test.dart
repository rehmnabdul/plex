import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_screens/plex_login_screen.dart';
import 'package:plex/plex_sp.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_user.dart';
import 'package:plex/plex_utils/plex_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

PlexApp _buildApp({bool useAuthorization = false}) {
  return PlexApp(
    themeFromColor: const Color(0xFF26A9E1),
    appInfo: PlexAppInfo(
      title: 'Profile Test',
      appLogo: const SizedBox.shrink(),
      initialRoute: '/home',
      versionName: 'v1.0.10',
    ),
    useAuthorization: useAuthorization,
    loginConfig: useAuthorization
        ? PlexLoginConfig(
            onLogin:
                (BuildContext context, String email, String password) async {
                  return PlexDemoUser();
                },
            userFromJson: (Map<String, dynamic> json) => PlexDemoUser(),
          )
        : null,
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

Widget _harness(Widget home) {
  return MaterialApp(
    navigatorKey: Get.key,
    navigatorObservers: <NavigatorObserver>[GetObserver(null, Get.routing)],
    theme: ThemeData(
      useMaterial3: true,
      extensions: <ThemeExtension<dynamic>>[PlexThemeData.fallback()],
    ),
    routes: <String, WidgetBuilder>{
      '/': (_) => home,
      PlexRoutesPaths.profilePath: (_) => const PlexProfileSettingsScreen(),
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await _initPrefs();
    PlexTheme.appTheme = null;
    PlexTheme.appTextTheme = null;
    PlexTheme.bindRebuild(null);
    PlexTheme.bindBrightness(null);
    enablePlexAnimations();
    _buildApp();
  });

  test(
    'resetAppearance clears persisted theme, seed, density, and brightness',
    () async {
      await PlexTheme.setThemePreset('emerald', notify: false);
      await PlexTheme.setSeedColor(const Color(0xFF112233), notify: false);
      await PlexTheme.setDensity(PlexDensity.compact, notify: false);
      PlexTheme.setBrightnessMode(ThemeMode.dark);

      await PlexTheme.resetAppearance(notify: false);

      expect(PlexTheme.getThemePresetId(), isNull);
      expect(PlexSp.instance.getInt(PlexTheme.themeSeedKey), isNull);
      expect(PlexTheme.getDensity(), PlexDensity.standard);
      expect(PlexTheme.getBrightnessMode(), ThemeMode.system);
      expect(PlexTheme.getActiveSeed(), const Color(0xFF26A9E1));
    },
  );

  testWidgets('capsule shows Settings when no user is signed in', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _harness(const Scaffold(body: Center(child: PlexUserCapsule()))),
    );

    expect(find.text('Settings'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
  });

  testWidgets('capsule tap opens the profile dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _harness(const Scaffold(body: Center(child: PlexUserCapsule()))),
    );

    await tester.tap(find.byType(PlexUserCapsule));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Profile and settings'), findsNothing);
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(find.text('Guest'), findsOneWidget);
    expect(
      find.text('This app is running without a signed-in user.'),
      findsOneWidget,
    );
  });

  testWidgets('capsule shows the signed-in user name', (
    WidgetTester tester,
  ) async {
    _buildApp(useAuthorization: true);
    await PlexSp.instance.setString(
      PlexSp.loggedInUser,
      jsonEncode(<String, String>{}),
    );

    await tester.pumpWidget(
      _harness(const Scaffold(body: Center(child: PlexUserCapsule()))),
    );

    expect(find.text('Demo User'), findsOneWidget);
    expect(find.text('DU'), findsOneWidget);
  });

  testWidgets(
    'settings controls persist theme, density, brightness, and animations',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _harness(const Scaffold(body: PlexProfileSettingsPanel())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Emerald'));
      await tester.pumpAndSettle();
      expect(PlexTheme.getThemePresetId(), 'emerald');

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(PlexTheme.getBrightnessMode(), ThemeMode.dark);

      await tester.tap(find.text('Compact'));
      await tester.pumpAndSettle();
      expect(PlexTheme.getDensity(), PlexDensity.compact);

      await tester.tap(find.text('Comfortable'));
      await tester.pumpAndSettle();
      expect(PlexTheme.getDensity(), PlexDensity.comfortable);
      expect(PlexSp.instance.getInt(PlexTheme.densityKey), 2);

      await tester.ensureVisible(find.text('Animations'));
      await tester.tap(find.text('Animations'));
      await tester.pumpAndSettle();
      expect(isPlexAnimationsEnable(), isFalse);

      await tester.ensureVisible(find.text('Reset appearance'));
      await tester.tap(find.text('Reset appearance'));
      await tester.pumpAndSettle();
      expect(PlexTheme.getThemePresetId(), isNull);
      expect(PlexTheme.getDensity(), PlexDensity.standard);
      expect(PlexTheme.getBrightnessMode(), ThemeMode.system);
      expect(isPlexAnimationsEnable(), isTrue);
    },
  );
}
