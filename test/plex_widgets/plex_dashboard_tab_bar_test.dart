import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_widgets/plex_dashboard_tab_bar.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      extensions: <ThemeExtension<dynamic>>[PlexThemeData.fallback()],
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('renders each title and marks the active tab selected', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2', 'Page 3'],
          activeIndex: 1,
          onSelect: (_) {},
          onClose: (_) {},
        ),
      ),
    );

    expect(find.text('Page 1'), findsOneWidget);
    expect(find.text('Page 2'), findsOneWidget);
    expect(find.text('Page 3'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Page 2')),
      matchesSemantics(
        isSelected: true,
        hasSelectedState: true,
        isButton: true,
        label: 'Page 2',
      ),
    );
  });

  testWidgets('tapping a tab calls onSelect with that index', (
    WidgetTester tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2'],
          activeIndex: 0,
          onSelect: (int index) => selected = index,
          onClose: (_) {},
        ),
      ),
    );

    await tester.tap(find.text('Page 2'));
    await tester.pump();

    expect(selected, 1);
  });

  testWidgets('close icon sits before the tab title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2'],
          activeIndex: 0,
          onSelect: (_) {},
          onClose: (_) {},
        ),
      ),
    );

    expect(
      tester.getCenter(find.byTooltip('Close').first).dx,
      lessThan(tester.getCenter(find.text('Page 1')).dx),
    );
  });

  testWidgets('tapping the tab edge still selects the tab', (
    WidgetTester tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2'],
          activeIndex: 0,
          onSelect: (int index) => selected = index,
          onClose: (_) {},
        ),
      ),
    );

    final Rect tabRect = tester.getRect(
      find.ancestor(of: find.text('Page 2'), matching: find.byType(InkWell)),
    );
    await tester.tapAt(Offset(tabRect.right - 4, tabRect.center.dy));
    await tester.pump();

    expect(selected, 1);
  });

  testWidgets('tapping close calls onClose without requiring select', (
    WidgetTester tester,
  ) async {
    int? closed;
    int? selected;
    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2'],
          activeIndex: 0,
          onSelect: (int index) => selected = index,
          onClose: (int index) => closed = index,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Close').at(1));
    await tester.pump();

    expect(closed, 1);
    expect(selected, isNull);
  });

  testWidgets('many long titles scroll horizontally without overflow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 280,
          child: PlexDashboardTabBar(
            titles: const <String>[
              'Very long dashboard page title one',
              'Very long dashboard page title two',
              'Very long dashboard page title three',
              'Very long dashboard page title four',
            ],
            activeIndex: 3,
            onSelect: (_) {},
            onClose: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets(
    'active tab uses a highlight border and inactive tabs use a light border',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          PlexDashboardTabBar(
            titles: const <String>['Page 1', 'Page 2'],
            activeIndex: 1,
            onSelect: (_) {},
            onClose: (_) {},
          ),
        ),
      );

      final PlexColorTokens colors = PlexThemeData.fallback().colors;
      expect(_tabBorderColor(tester, 'Page 2'), colors.brandPrimary);
      expect(_tabBorderColor(tester, 'Page 1'), colors.borderSubtle);
    },
  );

  test('palette fallback is stable for the same route', () {
    expect(
      plexDashboardTabColorForRoute('/page-1'),
      plexDashboardTabColorForRoute('/page-1'),
    );
    expect(
      plexDashboardTabBaseColor(
        route: '/page-2',
        color: const Color(0xFF112233),
      ),
      const Color(0xFF112233),
    );
    expect(
      plexDashboardTabBaseColor(route: '/page-2'),
      plexDashboardTabColorForRoute('/page-2'),
    );
  });

  testWidgets(
    'colorful tabs use a light fill, matching text and close icon, and a darker border',
    (WidgetTester tester) async {
      const Color page1 = Color(0xFF2563EB);
      const Color page2 = Color(0xFF059669);
      await tester.pumpWidget(
        _wrap(
          PlexDashboardTabBar(
            titles: const <String>['Page 1', 'Page 2'],
            colors: const <Color>[page1, page2],
            colorful: true,
            activeIndex: 1,
            onSelect: (_) {},
            onClose: (_) {},
          ),
        ),
      );

      expect(
        _tabFillColor(tester, 'Page 1'),
        plexDashboardTabFill(
          base: page1,
          selected: false,
          brightness: Brightness.light,
        ),
      );
      expect(
        _tabFillColor(tester, 'Page 2'),
        plexDashboardTabFill(
          base: page2,
          selected: true,
          brightness: Brightness.light,
        ),
      );
      expect(_tabTextColor(tester, 'Page 1'), page1);
      expect(_tabTextColor(tester, 'Page 2'), page2);
      expect(_tabCloseColor(tester, 'Page 1'), page1);
      expect(_tabCloseColor(tester, 'Page 2'), page2);
      expect(_tabBorderColor(tester, 'Page 1'), plexDashboardTabBorder(page1));
      expect(_tabBorderColor(tester, 'Page 2'), plexDashboardTabBorder(page2));
      expect(
        _tabFillColor(tester, 'Page 2'),
        isNot(_tabFillColor(tester, 'Page 1')),
      );
      expect(
        plexDashboardTabFill(
          base: page1,
          selected: false,
          brightness: Brightness.light,
        ).computeLuminance(),
        greaterThan(
          plexDashboardTabFill(
            base: page1,
            selected: true,
            brightness: Brightness.light,
          ).computeLuminance(),
        ),
      );
    },
  );

  testWidgets('selected tab is taller than inactive tabs and uses bold text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2'],
          activeIndex: 1,
          onSelect: (_) {},
          onClose: (_) {},
        ),
      ),
    );

    final double inactiveHeight = tester
        .getSize(
          find
              .ancestor(
                of: find.text('Page 1'),
                matching: find.byType(Material),
              )
              .first,
        )
        .height;
    final double selectedHeight = tester
        .getSize(
          find
              .ancestor(
                of: find.text('Page 2'),
                matching: find.byType(Material),
              )
              .first,
        )
        .height;
    expect(inactiveHeight, plexDashboardTabHeight);
    expect(
      selectedHeight,
      plexDashboardTabHeight + plexDashboardSelectedTabExtraHeight,
    );
    expect(
      tester.getSize(find.byType(PlexDashboardTabBar)).height,
      plexDashboardTabHeight + plexDashboardSelectedTabExtraHeight + 4,
    );
    expect(
      tester.widget<Text>(find.text('Page 2')).style?.fontWeight,
      FontWeight.w700,
    );
    expect(
      tester.widget<Text>(find.text('Page 1')).style?.fontWeight,
      FontWeight.w500,
    );
  });

  testWidgets('tab strip stays compact', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2'],
          activeIndex: 0,
          onSelect: (_) {},
          onClose: (_) {},
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(PlexDashboardTabBar)).height,
      plexDashboardTabHeight + plexDashboardSelectedTabExtraHeight + 4,
    );
    expect(plexDashboardTabHeight, 32);
  });

  testWidgets('right click shows tab close actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2', 'Page 3'],
          activeIndex: 1,
          onSelect: (_) {},
          onClose: (_) {},
        ),
      ),
    );

    await tester.tap(find.text('Page 2'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();

    expect(find.text('Close this tab'), findsOneWidget);
    expect(find.text('Close other tabs'), findsOneWidget);
    expect(find.text('Close all tabs'), findsOneWidget);
    expect(find.text('Close left tabs'), findsOneWidget);
    expect(find.text('Close right tabs'), findsOneWidget);
  });

  testWidgets('context menu close actions call the matching callbacks', (
    WidgetTester tester,
  ) async {
    int? closed;
    int? closedOthers;
    var closedAll = false;
    int? closedLeft;
    int? closedRight;

    await tester.pumpWidget(
      _wrap(
        PlexDashboardTabBar(
          titles: const <String>['Page 1', 'Page 2', 'Page 3'],
          activeIndex: 1,
          onSelect: (_) {},
          onClose: (int index) => closed = index,
          onCloseOthers: (int index) => closedOthers = index,
          onCloseAll: () => closedAll = true,
          onCloseLeft: (int index) => closedLeft = index,
          onCloseRight: (int index) => closedRight = index,
        ),
      ),
    );

    Future<void> choose(String label) async {
      await tester.tap(find.text('Page 2'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await choose('Close this tab');
    expect(closed, 1);

    await choose('Close other tabs');
    expect(closedOthers, 1);

    await choose('Close all tabs');
    expect(closedAll, isTrue);

    await choose('Close left tabs');
    expect(closedLeft, 1);

    await choose('Close right tabs');
    expect(closedRight, 1);
  });
}

Material _tabMaterial(WidgetTester tester, String title) {
  return tester.widget<Material>(
    find.ancestor(of: find.text(title), matching: find.byType(Material)).first,
  );
}

Color? _tabBorderColor(WidgetTester tester, String title) {
  final ShapeBorder? shape = _tabMaterial(tester, title).shape;
  if (shape is RoundedRectangleBorder) {
    return shape.side.color;
  }
  return null;
}

Color? _tabFillColor(WidgetTester tester, String title) {
  return _tabMaterial(tester, title).color;
}

Color? _tabTextColor(WidgetTester tester, String title) {
  return tester.widget<Text>(find.text(title)).style?.color;
}

Color? _tabCloseColor(WidgetTester tester, String title) {
  return tester
      .widget<IconButton>(
        find.descendant(
          of: find
              .ancestor(of: find.text(title), matching: find.byType(Material))
              .first,
          matching: find.byType(IconButton),
        ),
      )
      .color;
}
