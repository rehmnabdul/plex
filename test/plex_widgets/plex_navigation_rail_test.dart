import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_widgets/plex_navigation_rail.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PlexApp(
      appInfo: PlexAppInfo(
        title: 'Rail Test',
        appLogo: const SizedBox(height: 100, width: 100),
        initialRoute: '/home',
        versionName: 'v1.0.0',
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
  });

  testWidgets('does not overflow when height is bounded', (
    WidgetTester tester,
  ) async {
    final List<PlexRoute> destinations = <PlexRoute>[
      PlexRoute(
        route: '/a',
        title: 'Overview',
        category: 'Main',
        logo: const Icon(Icons.dashboard_outlined),
        screen: (BuildContext context, {dynamic data}) => const SizedBox(),
      ),
      PlexRoute(
        route: '/b',
        title: 'Reports',
        category: 'Main',
        logo: const Icon(Icons.bar_chart),
        screen: (BuildContext context, {dynamic data}) => const SizedBox(),
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          extensions: <ThemeExtension<dynamic>>[PlexThemeData.fallback()],
        ),
        home: Scaffold(
          body: SizedBox(
            height: 248,
            width: 280,
            child: PlexNavigationRail(
              extended: true,
              destinations: destinations,
              selectedDestination: 0,
              onSelectDestination: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
  });
}
