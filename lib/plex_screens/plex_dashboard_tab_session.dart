/// One open dashboard tab for an internal route.
class PlexDashboardTab {
  PlexDashboardTab({
    required this.routeIndex,
    required this.route,
    required this.title,
    required this.instanceId,
    this.data,
  });

  /// Index in the dashboard's rule-filtered route list.
  final int routeIndex;

  /// Route path used as tab identity.
  final String route;

  /// Label shown on the tab strip.
  final String title;

  /// Unique id so a reopened tab builds a fresh page instance.
  final int instanceId;

  /// Optional payload from dashboard navigation.
  dynamic data;
}

/// In-memory open/activate/close state for dashboard page tabs.
class PlexDashboardTabSession {
  PlexDashboardTabSession._({
    required this.defaultRouteIndex,
    required this.defaultRoute,
    required this.defaultTitle,
    required this.routeCount,
    required this._tabs,
    required this._nextInstanceId,
  }) : activeTabIndex = 0;

  /// Opens a session with a single tab for the default route.
  factory PlexDashboardTabSession.openDefault({
    required int defaultRouteIndex,
    required String defaultRoute,
    required String defaultTitle,
    required int routeCount,
    dynamic data,
  }) {
    _validateRouteIndex(defaultRouteIndex, routeCount);
    final PlexDashboardTabSession session = PlexDashboardTabSession._(
      defaultRouteIndex: defaultRouteIndex,
      defaultRoute: defaultRoute,
      defaultTitle: defaultTitle,
      routeCount: routeCount,
      tabs: <PlexDashboardTab>[],
      nextInstanceId: 0,
    );
    session._tabs.add(
      session._createTab(
        routeIndex: defaultRouteIndex,
        route: defaultRoute,
        title: defaultTitle,
        data: data,
      ),
    );
    return session;
  }

  final int defaultRouteIndex;
  final String defaultRoute;
  final String defaultTitle;
  final int routeCount;

  final List<PlexDashboardTab> _tabs;
  int _nextInstanceId;
  int activeTabIndex;

  /// Open tabs in strip order.
  List<PlexDashboardTab> get tabs => List<PlexDashboardTab>.unmodifiable(_tabs);

  /// Currently visible tab.
  PlexDashboardTab get activeTab => _tabs[activeTabIndex];

  /// Route index used to highlight the side menu.
  int get selectedRouteIndex => activeTab.routeIndex;

  /// Index of the open tab for [routeIndex], or `-1` when closed.
  int indexOfRoute(int routeIndex) {
    return _tabs.indexWhere(
      (PlexDashboardTab tab) => tab.routeIndex == routeIndex,
    );
  }

  /// Opens [routeIndex] or activates the existing tab for that route.
  ///
  /// When [data] is non-null, it replaces the tab payload. A null [data]
  /// keeps any payload already stored on an open tab.
  void openOrActivate({
    required int routeIndex,
    required String route,
    required String title,
    dynamic data,
  }) {
    _validateRouteIndex(routeIndex, routeCount);
    final int existingIndex = indexOfRoute(routeIndex);
    if (existingIndex != -1) {
      activeTabIndex = existingIndex;
      if (data != null) {
        _tabs[existingIndex].data = data;
      }
      return;
    }
    _tabs.add(
      _createTab(
        routeIndex: routeIndex,
        route: route,
        title: title,
        data: data,
      ),
    );
    activeTabIndex = _tabs.length - 1;
  }

  /// Shows the tab at [tabIndex]. Invalid indexes are ignored.
  void activate(int tabIndex) {
    if (tabIndex < 0 || tabIndex >= _tabs.length) return;
    activeTabIndex = tabIndex;
  }

  /// Closes the tab at [tabIndex].
  ///
  /// Closing the last remaining tab immediately reopens the default route.
  void close(int tabIndex) {
    if (tabIndex < 0 || tabIndex >= _tabs.length) return;

    final bool closingActive = tabIndex == activeTabIndex;
    _tabs.removeAt(tabIndex);

    if (_tabs.isEmpty) {
      _reopenDefault();
      return;
    }

    if (!closingActive) {
      if (tabIndex < activeTabIndex) {
        activeTabIndex -= 1;
      }
      return;
    }

    activeTabIndex = tabIndex > 0 ? tabIndex - 1 : 0;
  }

  /// Closes every tab except [tabIndex] and activates the remaining tab.
  void closeOthers(int tabIndex) {
    if (tabIndex < 0 || tabIndex >= _tabs.length) return;
    if (_tabs.length == 1) {
      activeTabIndex = 0;
      return;
    }
    final PlexDashboardTab kept = _tabs[tabIndex];
    _tabs
      ..clear()
      ..add(kept);
    activeTabIndex = 0;
  }

  /// Closes every tab and reopens the default route.
  void closeAll() {
    _tabs.clear();
    _reopenDefault();
  }

  /// Closes tabs to the left of [tabIndex].
  ///
  /// If the active tab was closed, [tabIndex] becomes active.
  void closeLeft(int tabIndex) {
    if (tabIndex <= 0 || tabIndex >= _tabs.length) return;
    final bool activeClosed = activeTabIndex < tabIndex;
    _tabs.removeRange(0, tabIndex);
    activeTabIndex = activeClosed ? 0 : activeTabIndex - tabIndex;
  }

  /// Closes tabs to the right of [tabIndex].
  ///
  /// If the active tab was closed, [tabIndex] becomes active.
  void closeRight(int tabIndex) {
    if (tabIndex < 0 || tabIndex >= _tabs.length - 1) return;
    final bool activeClosed = activeTabIndex > tabIndex;
    _tabs.removeRange(tabIndex + 1, _tabs.length);
    if (activeClosed) {
      activeTabIndex = tabIndex;
    }
  }

  void _reopenDefault() {
    _tabs.add(
      _createTab(
        routeIndex: defaultRouteIndex,
        route: defaultRoute,
        title: defaultTitle,
      ),
    );
    activeTabIndex = 0;
  }

  PlexDashboardTab _createTab({
    required int routeIndex,
    required String route,
    required String title,
    dynamic data,
  }) {
    final PlexDashboardTab tab = PlexDashboardTab(
      routeIndex: routeIndex,
      route: route,
      title: title,
      instanceId: _nextInstanceId,
      data: data,
    );
    _nextInstanceId += 1;
    return tab;
  }

  static void _validateRouteIndex(int routeIndex, int routeCount) {
    if (routeIndex < 0 || routeIndex >= routeCount) {
      throw Exception('Invalid Screen Index');
    }
  }
}
