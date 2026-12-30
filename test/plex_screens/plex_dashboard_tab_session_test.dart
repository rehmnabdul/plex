import 'package:flutter_test/flutter_test.dart';
import 'package:plex/plex_screens/plex_dashboard_tab_session.dart';

PlexDashboardTabSession _session() {
  return PlexDashboardTabSession.openDefault(
    defaultRouteIndex: 0,
    defaultRoute: '/page-1',
    defaultTitle: 'Page 1',
    routeCount: 3,
  );
}

void _openPage2(PlexDashboardTabSession session, {dynamic data}) {
  session.openOrActivate(
    routeIndex: 1,
    route: '/page-2',
    title: 'Page 2',
    data: data,
  );
}

void _openPage3(PlexDashboardTabSession session) {
  session.openOrActivate(routeIndex: 2, route: '/page-3', title: 'Page 3');
}

void main() {
  test('starts with the default tab active', () {
    final PlexDashboardTabSession session = _session();

    expect(session.tabs, hasLength(1));
    expect(session.activeTab.route, '/page-1');
    expect(session.selectedRouteIndex, 0);
    expect(session.activeTabIndex, 0);
  });

  test('opening Page 2 appends a tab and keeps Page 1 open', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);

    expect(session.tabs.map((PlexDashboardTab tab) => tab.route), <String>[
      '/page-1',
      '/page-2',
    ]);
    expect(session.activeTab.route, '/page-2');
    expect(session.selectedRouteIndex, 1);
  });

  test('opening Page 3 appends a third tab', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    _openPage3(session);

    expect(session.tabs.map((PlexDashboardTab tab) => tab.title), <String>[
      'Page 1',
      'Page 2',
      'Page 3',
    ]);
    expect(session.activeTab.route, '/page-3');
  });

  test('reopening Page 2 activates the existing tab', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    _openPage3(session);
    _openPage2(session);

    expect(session.tabs, hasLength(3));
    expect(session.activeTab.route, '/page-2');
    expect(session.activeTabIndex, 1);
  });

  test('activate switches the selected route index', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    _openPage3(session);
    session.activate(0);

    expect(session.activeTab.route, '/page-1');
    expect(session.selectedRouteIndex, 0);
  });

  test('closing an inactive tab keeps the active route', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    _openPage3(session);
    session.close(1);

    expect(session.tabs.map((PlexDashboardTab tab) => tab.route), <String>[
      '/page-1',
      '/page-3',
    ]);
    expect(session.activeTab.route, '/page-3');
  });

  test('closing the active middle tab selects the previous neighbor', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    _openPage3(session);
    session.activate(1);
    session.close(1);

    expect(session.tabs.map((PlexDashboardTab tab) => tab.route), <String>[
      '/page-1',
      '/page-3',
    ]);
    expect(session.activeTab.route, '/page-1');
  });

  test('closing the last tab restores the default route', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    session.close(1);
    session.close(0);

    expect(session.tabs, hasLength(1));
    expect(session.activeTab.route, '/page-1');
    expect(session.selectedRouteIndex, 0);
  });

  test('non-null data updates an already open tab', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session, data: 'first');
    session.openOrActivate(
      routeIndex: 1,
      route: '/page-2',
      title: 'Page 2',
      data: 'second',
    );

    expect(session.tabs, hasLength(2));
    expect(session.activeTab.data, 'second');
  });

  test('null data keeps the existing tab payload', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session, data: 'kept');
    _openPage2(session);

    expect(session.activeTab.data, 'kept');
  });

  test('closeOthers keeps the chosen tab and activates it', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    _openPage3(session);
    session.closeOthers(0);

    expect(session.tabs.map((PlexDashboardTab tab) => tab.route), <String>[
      '/page-1',
    ]);
    expect(session.activeTab.route, '/page-1');
  });

  test('closeAll restores the default route', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    _openPage3(session);
    session.closeAll();

    expect(session.tabs, hasLength(1));
    expect(session.activeTab.route, '/page-1');
    expect(session.selectedRouteIndex, 0);
  });

  test('closeLeft removes earlier tabs and keeps the chosen tab active', () {
    final PlexDashboardTabSession session = _session();

    _openPage2(session);
    _openPage3(session);
    session.activate(0);
    session.closeLeft(2);

    expect(session.tabs.map((PlexDashboardTab tab) => tab.route), <String>[
      '/page-3',
    ]);
    expect(session.activeTab.route, '/page-3');
  });

  test(
    'closeRight removes later tabs and keeps the active tab when possible',
    () {
      final PlexDashboardTabSession session = _session();

      _openPage2(session);
      _openPage3(session);
      session.activate(0);
      session.closeRight(1);

      expect(session.tabs.map((PlexDashboardTab tab) => tab.route), <String>[
        '/page-1',
        '/page-2',
      ]);
      expect(session.activeTab.route, '/page-1');
    },
  );

  test('out of range indexes throw', () {
    final PlexDashboardTabSession session = _session();

    expect(
      () => session.openOrActivate(
        routeIndex: 9,
        route: '/missing',
        title: 'Missing',
      ),
      throwsException,
    );
  });
}
