import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_sp.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_widgets.dart';
import 'package:plex/plex_widgets/plex_dashboard_tab_bar.dart';
import 'package:plex/plex_widgets/plex_navigation_rail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage();

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const Text('Page 1 body'),
        TextField(controller: _controller),
      ],
    );
  }
}

PlexApp _buildApp({
  required bool enableDashboardTabs,
  bool colorfulDashboardTabs = false,
  Color? page2Color,
}) {
  return PlexApp(
    themeFromColor: const Color(0xFF26A9E1),
    appInfo: PlexAppInfo(
      title: 'Dashboard Tabs Test',
      appLogo: const SizedBox.shrink(),
      initialRoute: '/page-1',
    ),
    dashboardConfig: PlexDashboardConfig(
      enableDashboardTabs: enableDashboardTabs,
      colorfulDashboardTabs: colorfulDashboardTabs,
      disableExpandNavigationRail: false,
      dashboardScreens: <PlexRoute>[
        PlexRoute(
          route: '/page-1',
          title: 'Page 1',
          logo: const Icon(Icons.looks_one),
          screen: (BuildContext context, {dynamic data}) =>
              const _KeepAlivePage(),
        ),
        PlexRoute(
          route: '/page-2',
          title: 'Page 2',
          color: page2Color,
          logo: const Icon(Icons.looks_two),
          screen: (BuildContext context, {dynamic data}) =>
              const Text('Page 2 body'),
        ),
        PlexRoute(
          route: '/page-3',
          title: 'Page 3',
          logo: const Icon(Icons.looks_3),
          screen: (BuildContext context, {dynamic data}) =>
              const Text('Page 3 body'),
        ),
        PlexRoute(
          route: '/external',
          title: 'External',
          logo: const Icon(Icons.open_in_new),
          external: true,
          screen: (BuildContext context, {dynamic data}) =>
              const Text('External body'),
        ),
      ],
    ),
  );
}

Future<void> _initPrefs() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  PlexSp.instance.resetForTest();
  await PlexSp.instance.initialize();
  disablePlexAnimations();
}

Widget _harness() {
  return MaterialApp(
    navigatorKey: Get.key,
    navigatorObservers: <NavigatorObserver>[GetObserver(null, Get.routing)],
    theme: ThemeData(
      useMaterial3: true,
      extensions: <ThemeExtension<dynamic>>[PlexThemeData.fallback()],
    ),
    routes: <String, WidgetBuilder>{
      '/external': (_) => const Scaffold(body: Text('External stacked')),
    },
    home: PlexDashboardScreen((ThemeMode mode) {}, useScaffold: true),
  );
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required bool enableDashboardTabs,
  bool colorfulDashboardTabs = false,
  Color? page2Color,
}) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  _buildApp(
    enableDashboardTabs: enableDashboardTabs,
    colorfulDashboardTabs: colorfulDashboardTabs,
    page2Color: page2Color,
  );
  await tester.pumpWidget(_harness());
  await tester.pump();
}

Color? _tabTextColor(WidgetTester tester, String title) {
  return tester.widget<Text>(_tabText(title)).style?.color;
}

Color? _tabBorderColor(WidgetTester tester, String title) {
  final Material material = tester.widget<Material>(
    find.ancestor(of: _tabText(title), matching: find.byType(Material)).first,
  );
  final ShapeBorder? shape = material.shape;
  if (shape is RoundedRectangleBorder) {
    return shape.side.color;
  }
  return null;
}

Finder _railText(String title) {
  return find.descendant(
    of: find.byType(PlexNavigationRail),
    matching: find.text(title),
  );
}

Finder _tabText(String title) {
  return find.descendant(
    of: find.byType(PlexDashboardTabBar),
    matching: find.text(title),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('colorfulDashboardTabs defaults to false', () {
    final PlexDashboardConfig config = PlexDashboardConfig(
      dashboardScreens: const <PlexRoute>[],
    );
    expect(config.colorfulDashboardTabs, isFalse);
  });

  setUp(() async {
    await _initPrefs();
    PlexTheme.appTheme = null;
    PlexTheme.appTextTheme = null;
    PlexTheme.bindRebuild(null);
    PlexTheme.bindBrightness(null);
  });

  testWidgets('shows the default page tab on first frame', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    expect(find.byType(PlexDashboardTabBar), findsOneWidget);
    expect(_tabText('Page 1'), findsOneWidget);
    expect(find.text('Page 1 body'), findsOneWidget);
  });

  testWidgets('opens a second tab from the rail', (WidgetTester tester) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    await tester.tap(_railText('Page 2'));
    await tester.pump();

    expect(_tabText('Page 1'), findsOneWidget);
    expect(_tabText('Page 2'), findsOneWidget);
    expect(find.text('Page 2 body'), findsOneWidget);
    expect(find.text('Page 1 body'), findsNothing);
  });

  testWidgets('tapping a tab shows that page again', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    await tester.tap(_railText('Page 2'));
    await tester.pump();
    await tester.tap(_tabText('Page 1'));
    await tester.pump();

    expect(find.text('Page 1 body'), findsOneWidget);
    expect(find.text('Page 2 body'), findsNothing);
  });

  testWidgets('rail highlight follows the active tab', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    await tester.tap(_railText('Page 2'));
    await tester.pump();

    final PlexNavigationRail rail = tester.widget<PlexNavigationRail>(
      find.byType(PlexNavigationRail),
    );
    expect(rail.selectedDestination, 1);

    await tester.tap(_tabText('Page 1'));
    await tester.pump();

    final PlexNavigationRail railAfterTab = tester.widget<PlexNavigationRail>(
      find.byType(PlexNavigationRail),
    );
    expect(railAfterTab.selectedDestination, 0);
  });

  testWidgets('closing a tab leaves the remaining page', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    await tester.tap(_railText('Page 2'));
    await tester.pump();
    await tester.tap(find.byTooltip('Close').at(1));
    await tester.pump();

    expect(_tabText('Page 2'), findsNothing);
    expect(_tabText('Page 1'), findsOneWidget);
    expect(find.text('Page 1 body'), findsOneWidget);
  });

  testWidgets('closing the last tab restores the default page', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    await tester.tap(find.byTooltip('Close').first);
    await tester.pump();

    expect(_tabText('Page 1'), findsOneWidget);
    expect(find.text('Page 1 body'), findsOneWidget);
  });

  testWidgets('external rail items do not add a tab', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    await tester.tap(_railText('External'));
    await tester.pumpAndSettle();

    expect(find.text('External stacked'), findsOneWidget);

    Get.back();
    await tester.pumpAndSettle();

    expect(_tabText('External'), findsNothing);
    expect(_tabText('Page 1'), findsOneWidget);
    expect(find.text('Page 1 body'), findsOneWidget);
  });

  testWidgets('keeps page state when switching tabs', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    await tester.enterText(find.byType(TextField), 'kept state');
    await tester.tap(_railText('Page 2'));
    await tester.pump();
    await tester.tap(_tabText('Page 1'));
    await tester.pump();

    expect(find.text('kept state'), findsOneWidget);
  });

  testWidgets('right click close other tabs keeps the chosen page', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    await tester.tap(_railText('Page 2'));
    await tester.pump();
    await tester.tap(_railText('Page 3'));
    await tester.pump();

    await tester.tap(_tabText('Page 2'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close other tabs'));
    await tester.pumpAndSettle();

    expect(_tabText('Page 1'), findsNothing);
    expect(_tabText('Page 2'), findsOneWidget);
    expect(_tabText('Page 3'), findsNothing);
    expect(find.text('Page 2 body'), findsOneWidget);
  });

  testWidgets('flag off replaces the body and hides the tab strip', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: false);

    expect(find.byType(PlexDashboardTabBar), findsNothing);
    expect(find.text('Page 1 body'), findsOneWidget);

    await tester.tap(_railText('Page 2'));
    await tester.pump();

    expect(find.byType(PlexDashboardTabBar), findsNothing);
    expect(find.text('Page 2 body'), findsOneWidget);
    expect(find.text('Page 1 body'), findsNothing);
  });

  testWidgets('colorful tabs stay off by default and keep the accent border', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(tester, enableDashboardTabs: true);

    expect(
      _tabTextColor(tester, 'Page 1'),
      isNot(plexDashboardTabColorForRoute('/page-1')),
    );
    expect(
      _tabBorderColor(tester, 'Page 1'),
      isNot(plexDashboardTabBorder(plexDashboardTabColorForRoute('/page-1'))),
    );
  });

  testWidgets('colorful tabs use the route color when one is set', (
    WidgetTester tester,
  ) async {
    const Color page2Color = Color(0xFFB45309);
    await _pumpDashboard(
      tester,
      enableDashboardTabs: true,
      colorfulDashboardTabs: true,
      page2Color: page2Color,
    );

    await tester.tap(_railText('Page 2'));
    await tester.pump();

    expect(_tabTextColor(tester, 'Page 2'), page2Color);
    expect(
      _tabBorderColor(tester, 'Page 2'),
      plexDashboardTabBorder(page2Color),
    );
  });

  testWidgets('colorful tabs fall back to a stable palette color', (
    WidgetTester tester,
  ) async {
    await _pumpDashboard(
      tester,
      enableDashboardTabs: true,
      colorfulDashboardTabs: true,
    );

    final Color expected = plexDashboardTabColorForRoute('/page-1');
    expect(_tabTextColor(tester, 'Page 1'), expected);
    expect(_tabBorderColor(tester, 'Page 1'), plexDashboardTabBorder(expected));
  });
}
