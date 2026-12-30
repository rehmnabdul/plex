part of '../plex_package.dart';

/// Dashboard chrome options for navigation, theme switches, and notifications.
class PlexDashboardConfig {
  PlexDashboardConfig({
    this.appbarActions,
    required this.dashboardScreens,
    this.disableExpandNavigationRail = false,
    this.disableNavigationRail = false,
    this.disableBottomNavigation = false,
    this.enableNotifications = false,
    this.showAnimationSwitch = true,
    this.showThemeSwitch = true,
    this.showBrightnessSwitch = true,
    this.showThemePresetSwitch = true,
    this.showDensitySwitch = true,
    this.navigationRailElevation,
    this.navigationRailBackgroundColor,
    this.hideNavigationRailLogo = false,
    this.hideNavigationRailLogoWidth = double.maxFinite,
    this.hideNavigationRailLogoHeight = 100,
    this.hideNavigationRailVersionInfo = false,
    this.navigationRailTopWidgets,
    this.navigationRailBottomWidgets,
    this.useBackground = false,
    this.backgroundType = PlexBackgroundType.neoGlass,
    this.enableDashboardTabs = false,
    this.colorfulDashboardTabs = false,
  });

  PlexWidgetController<Widget?> _dashboardAlertUiController =
      PlexWidgetController();

  PlexWidgetController<Widget?> get dashboardAlertUiController {
    if (_dashboardAlertUiController.isDisposed) {
      _dashboardAlertUiController = PlexWidgetController<Widget?>(
        data: _dashboardAlertUiController.data,
      );
    }
    return _dashboardAlertUiController;
  }

  ///Hide and Show appearance options on the profile and settings page
  final bool showAnimationSwitch;
  final bool showThemeSwitch;
  final bool showBrightnessSwitch;
  final bool showThemePresetSwitch;
  final bool showDensitySwitch;

  final bool useBackground;
  final PlexBackgroundType backgroundType;

  ///Hide and Show Notification Button from the AppBar
  final bool enableNotifications;

  ///This [dashboardScreens] list will contains all the routes information for Application
  final List<PlexRoute> dashboardScreens;

  ///This [disableExpandNavigationRail] will disable Left NavigationRail from Expanding
  final bool disableExpandNavigationRail;

  ///This [disableNavigationRail] will disable Left NavigationRail from Screen
  ///Left Drawer Still Visible
  final bool disableNavigationRail;

  ///This [disableBottomNavigation] will disable Bottom Navigation from Screen
  ///Left Drawer Still visible
  final bool disableBottomNavigation;

  /// When true, internal dashboard pages open as browser-style tabs.
  ///
  /// Existing apps keep the current single-page dashboard when this is false.
  /// External routes still open on the navigator stack.
  final bool enableDashboardTabs;

  /// When true and [enableDashboardTabs] is true, each open tab uses a light
  /// tint of its route color, matching title and close icon, a slightly darker
  /// selected fill, and a darker same-hue border.
  ///
  /// Defaults to false, which keeps the current transparent tabs and accent
  /// selected border.
  final bool colorfulDashboardTabs;

  ///This [appbarActions] will be available on top right submenu link
  final List<MenuItemButton> Function(
    PlexState<PlexScreen> state,
    BuildContext context,
  )?
  appbarActions;

  final double? navigationRailElevation;
  final Color? navigationRailBackgroundColor;
  final bool hideNavigationRailLogo;
  final double hideNavigationRailLogoWidth;
  final double hideNavigationRailLogoHeight;
  final bool hideNavigationRailVersionInfo;
  final List<Widget> Function(
    PlexState<PlexScreen> state,
    BuildContext context,
  )?
  navigationRailTopWidgets;
  final List<Widget> Function(
    PlexState<PlexScreen> state,
    BuildContext context,
  )?
  navigationRailBottomWidgets;

  ///Return Current Application Biuild Context
  BuildContext? buildContext;

  ///Navigate to other screen present in Dashboard Screen
  void navigateOnDashboard(int index, {dynamic data}) {
    if (index < 0 || index >= dashboardScreens.length) {
      throw Exception("Invalid Screen Index");
    }
    onNavigation?.call(index, data);
  }

  Function(int index, dynamic data)? onNavigation;

  late List<PlexRoute> _routes;

  int indexOfRoute(String route) {
    return _routes.indexWhere((screen) => screen.route == route);
  }
}

/// Application shell with navigation rail, app bar, and dashboard pages.
class PlexDashboardScreen extends PlexScreen {
  const PlexDashboardScreen(
    this.handleBrightnessChange, {
    super.key,
    super.useScaffold,
    super.useBackground,
    super.backgroundType,
    this.handleThemeChanged,
  });

  final Function(ThemeMode mode) handleBrightnessChange;
  final VoidCallback? handleThemeChanged;

  @override
  PlexState<PlexDashboardScreen> createState() => _PlexDashboardScreenState();
}

class _PlexDashboardScreenState extends PlexState<PlexDashboardScreen> {
  final int maxBottomNavDestinations = 4;
  PlexPair<int, dynamic> navigationSelectedIndex = PlexPair.create(-1, null);
  PlexDashboardTabSession? _tabSession;
  var notificationVisibilityController = PlexWidgetController<int>(data: 0);
  var notificationCountController = PlexWidgetController<int>(data: 0);

  PlexUser? user;

  @override
  void initState() {
    user = PlexApp.app.getUser();
    if (PlexApp.app.useAuthorization && user == null) {
      PlexApp.app.logout();
    }
    super.initState();

    PlexApp.app._loadingDelegate = (isLoading) {
      isLoading ? showLoading() : hideLoading();
    };
    PlexApp.app._isLoadingDelegate = () => isLoading();
    PlexApp.app._notificationDelegate = () =>
        notificationCountController.setValue(PlexApp.app._notifications.length);
    PlexApp.app.dashboardConfig?._routes =
        PlexApp.app.dashboardConfig?.dashboardScreens ??
        List.empty(growable: true);
    PlexApp.app.dashboardConfig?._routes = PlexApp.app.dashboardConfig!._routes
        .where((element) {
          if (element.rule == null) return true;
          if (user == null) return true;
          if ((user!.getLoggedInRules() ?? List.empty()).isEmpty) return false;
          return user!.getLoggedInRules()!.contains(element.rule);
        })
        .toList();

    if (PlexApp.app.dashboardConfig!._routes.isEmpty) {
      delay(() => PlexApp.app.logout());
    } else {
      var index = PlexApp.app.dashboardConfig!._routes.indexWhere(
        (element) => element.route == PlexApp.app.getInitialPath(),
      );
      navigationSelectedIndex = PlexPair.create(index == -1 ? 0 : index, null);
      _openDefaultDashboardTab();
    }

    PlexApp.app.dashboardConfig?.onNavigation = (index, data) {
      _selectDashboardRoute(index, data: data);
    };
  }

  bool get _dashboardTabsEnabled =>
      PlexApp.app.dashboardConfig?.enableDashboardTabs == true;

  void _openDefaultDashboardTab() {
    if (!_dashboardTabsEnabled) return;
    final List<PlexRoute> routes = PlexApp.app.dashboardConfig!._routes;
    if (routes.isEmpty) return;
    final int defaultIndex = navigationSelectedIndex.first;
    final PlexRoute defaultRoute = routes[defaultIndex];
    _tabSession = PlexDashboardTabSession.openDefault(
      defaultRouteIndex: defaultIndex,
      defaultRoute: defaultRoute.route,
      defaultTitle: defaultRoute.title,
      routeCount: routes.length,
    );
    _syncSelectionFromTabs();
  }

  void _syncSelectionFromTabs() {
    final PlexDashboardTabSession? session = _tabSession;
    if (session == null) return;
    navigationSelectedIndex = PlexPair.create(
      session.selectedRouteIndex,
      session.activeTab.data,
    );
  }

  void _selectDashboardRoute(int index, {dynamic data}) {
    final List<PlexRoute> routes = PlexApp.app.dashboardConfig!._routes;
    if (routes.isEmpty) return;
    final int resolvedIndex = index == -1 ? 0 : index;
    if (resolvedIndex < 0 || resolvedIndex >= routes.length) return;

    final PlexRoute route = routes[resolvedIndex];
    if (route.external == true) {
      Plex.toNamed(route.route);
      return;
    }

    if (_dashboardTabsEnabled && _tabSession != null) {
      _tabSession!.openOrActivate(
        routeIndex: resolvedIndex,
        route: route.route,
        title: route.title,
        data: data,
      );
      _syncSelectionFromTabs();
      setState(() {});
      return;
    }

    setState(() {
      navigationSelectedIndex = PlexPair.create(resolvedIndex, data);
    });
  }

  void _activateDashboardTab(int tabIndex) {
    final PlexDashboardTabSession? session = _tabSession;
    if (session == null) return;
    session.activate(tabIndex);
    _syncSelectionFromTabs();
    setState(() {});
  }

  void _closeDashboardTab(int tabIndex) {
    _applyTabSessionChange((PlexDashboardTabSession session) {
      session.close(tabIndex);
    });
  }

  void _closeOtherDashboardTabs(int tabIndex) {
    _applyTabSessionChange((PlexDashboardTabSession session) {
      session.closeOthers(tabIndex);
    });
  }

  void _closeAllDashboardTabs() {
    _applyTabSessionChange((PlexDashboardTabSession session) {
      session.closeAll();
    });
  }

  void _closeLeftDashboardTabs(int tabIndex) {
    _applyTabSessionChange((PlexDashboardTabSession session) {
      session.closeLeft(tabIndex);
    });
  }

  void _closeRightDashboardTabs(int tabIndex) {
    _applyTabSessionChange((PlexDashboardTabSession session) {
      session.closeRight(tabIndex);
    });
  }

  void _applyTabSessionChange(
    void Function(PlexDashboardTabSession session) change,
  ) {
    final PlexDashboardTabSession? session = _tabSession;
    if (session == null) return;
    change(session);
    _syncSelectionFromTabs();
    setState(() {});
  }

  Widget _buildDashboardPageBody(BuildContext context) {
    final List<PlexRoute> routes = PlexApp.app.dashboardConfig!._routes;
    final PlexDashboardTabSession? session = _tabSession;
    if (_dashboardTabsEnabled && session != null) {
      return Column(
        children: [
          PlexDashboardTabBar(
            titles: session.tabs
                .map((PlexDashboardTab tab) => tab.title)
                .toList(),
            colorful:
                PlexApp.app.dashboardConfig?.colorfulDashboardTabs == true,
            colors: session.tabs.map((PlexDashboardTab tab) {
              final PlexRoute route = routes[tab.routeIndex];
              return plexDashboardTabBaseColor(
                route: route.route,
                color: route.color,
              );
            }).toList(),
            activeIndex: session.activeTabIndex,
            onSelect: _activateDashboardTab,
            onClose: _closeDashboardTab,
            onCloseOthers: _closeOtherDashboardTabs,
            onCloseAll: _closeAllDashboardTabs,
            onCloseLeft: _closeLeftDashboardTabs,
            onCloseRight: _closeRightDashboardTabs,
          ),
          Expanded(
            child: IndexedStack(
              index: session.activeTabIndex,
              sizing: StackFit.expand,
              children: [
                for (final PlexDashboardTab tab in session.tabs)
                  KeyedSubtree(
                    key: ValueKey<String>('${tab.route}#${tab.instanceId}'),
                    child: routes[tab.routeIndex].screen(
                      context,
                      data: tab.data,
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    }

    return routes[navigationSelectedIndex.first].screen(
      context,
      data: navigationSelectedIndex.second,
    );
  }

  @override
  void dispose() {
    super.dispose();
    PlexApp.app._loadingDelegate = null;
    PlexApp.app._isLoadingDelegate = null;
    PlexApp.app._notificationDelegate = null;
  }

  @override
  PreferredSizeWidget? buildAppBar() {
    return null;
  }

  @override
  Widget? buildSideNavigation() {
    return NavigationDrawer(
      selectedIndex: navigationSelectedIndex.first,
      onDestinationSelected: (index) {
        key.currentState?.closeDrawer();
        _selectDashboardRoute(index);
      },
      children: [
        if (PlexApp.app.customDrawerHeader != null) ...{
          PlexApp.app.customDrawerHeader!.call(),
        } else ...{
          Container(
            color: PlexTheme.getActiveTheme(context).secondaryHeaderColor,
            child: Padding(
              padding: const EdgeInsets.all(PlexDim.large),
              child: Column(
                children: [
                  SizedBox(height: 100, child: PlexApp.app.getLogo(context)),
                  if (PlexApp.app.appInfo.versionName != null) ...[
                    Text("Version: ${PlexApp.app.appInfo.versionName}"),
                  ],
                ],
              ),
            ),
          ),
        },
        spaceMedium(),
        ..._createSideNavigationButtons(),
      ],
    );
  }

  @override
  Widget? buildBottomNavigation() {
    if (PlexApp.app.dashboardConfig!.disableBottomNavigation) return null;
    if (!smallScreen || (PlexApp.app.dashboardConfig!._routes.length) <= 1) {
      return null;
    }
    return NavigationBar(
      selectedIndex: navigationSelectedIndex.first > maxBottomNavDestinations
          ? maxBottomNavDestinations
          : navigationSelectedIndex.first,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      animationDuration: const Duration(milliseconds: 500),
      onDestinationSelected: (int index) {
        _selectDashboardRoute(index);
      },
      destinations: [
        if (PlexApp.app.dashboardConfig!._routes.length >
            maxBottomNavDestinations) ...{
          ...PlexApp.app.dashboardConfig!._routes
              .sublist(0, maxBottomNavDestinations)
              .map(
                (destination) => NavigationDestination(
                  label: destination.shortTitle ?? destination.title,
                  icon: destination.logo ?? const Icon(Icons.circle),
                  selectedIcon: destination.logo,
                  tooltip: destination.title,
                ),
              ),
          MenuAnchor(
            menuChildren: [
              ...PlexApp.app.dashboardConfig!._routes
                  .sublist(maxBottomNavDestinations)
                  .map(
                    (e) => MenuItemButton(
                      onPressed: () {
                        _selectDashboardRoute(
                          PlexApp.app.dashboardConfig!._routes.indexWhere(
                            (i) => i.route == e.route,
                          ),
                        );
                      },
                      leadingIcon: e.logo ?? const Icon(Icons.logout),
                      child: Text(e.shortTitle ?? e.title),
                    ),
                  ),
            ],
            builder: (context, controller, child) {
              return IconButton(
                onPressed: () {
                  if (controller.isOpen) {
                    controller.close();
                  } else {
                    controller.open();
                  }
                },
                icon: const Icon(Icons.more),
              );
            },
          ),
        } else ...{
          ...PlexApp.app.dashboardConfig!._routes.map(
            (destination) => NavigationDestination(
              label: destination.shortTitle ?? destination.title,
              icon: destination.logo ?? const Icon(Icons.circle),
              selectedIcon: destination.logo,
              tooltip: destination.title,
            ),
          ),
        },
      ],
    );
  }

  List<Widget> _createSideNavigationButtons() {
    var menus = List<Widget>.empty(growable: true);
    String? prevCategory;
    for (var e in PlexApp.app.dashboardConfig!._routes) {
      if (prevCategory != e.category) {
        prevCategory = e.category;
        menus.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
            child: Text(
              prevCategory,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        );
      }
      menus.add(
        PlexApp.app.generateDrawerNavigationButton?.call(e) ??
            NavigationDrawerDestination(
              icon: e.logo ?? Container(),
              label: Text(e.title),
            ),
      );
    }
    if (menus.isNotEmpty && menus.first is Divider) {
      menus.removeAt(0);
    }
    return menus;
  }

  @override
  Widget buildBody() {
    PlexApp.app.dashboardConfig!.buildContext = context;
    var body = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!PlexApp.app.dashboardConfig!.disableNavigationRail) ...{
          if (!smallScreen &&
              PlexApp.app.dashboardConfig!._routes.isNotEmpty) ...{
            Padding(
              padding: const EdgeInsets.all(PlexDim.small),
              child: createWidget(() {
                var navRailWidget = ScrollConfiguration(
                  behavior: PlexScrollBehavior(
                    showScrollbar: false,
                    scrollPhysics: BouncingScrollPhysics(),
                  ),
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: PlexNavigationRail(
                      topWidgets: PlexApp
                          .app
                          .dashboardConfig!
                          .navigationRailTopWidgets
                          ?.call(this, context),
                      bottomWidgets: PlexApp
                          .app
                          .dashboardConfig!
                          .navigationRailBottomWidgets
                          ?.call(this, context),
                      extended:
                          !PlexApp
                              .app
                              .dashboardConfig!
                              .disableExpandNavigationRail &&
                          (largeScreen || extLargeScreen),
                      backgroundColor: Colors.transparent,
                      selectedDestination: navigationSelectedIndex.first,
                      destinations: PlexApp.app.dashboardConfig!._routes,
                      onSelectDestination: (index) {
                        _selectDashboardRoute(index);
                      },
                    ),
                  ),
                );
                if (widget.useBackground &&
                    widget.backgroundType == PlexBackgroundType.neoGlass) {
                  return PlexCardGlassEffect(child: navRailWidget);
                }
                return PlexCard(
                  margin: EdgeInsets.zero,
                  color:
                      PlexApp
                          .app
                          .dashboardConfig!
                          .navigationRailBackgroundColor ??
                      PlexTheme.getActiveTheme(context)
                          .navigationRailTheme
                          .backgroundColor,
                  elevation:
                      PlexApp.app.dashboardConfig!.navigationRailElevation ??
                      PlexDim.large,
                  shadowColor: PlexTheme.getActiveTheme(context).primaryColor,
                  child: navRailWidget,
                ).scaleAnim();
              }),
            ),
          },
        },
        if (navigationSelectedIndex.first != -1) ...{
          Expanded(
            child: Column(
              children: [
                PlexWidget(
                  controller:
                      PlexApp.app.dashboardConfig!.dashboardAlertUiController,
                  createWidget: (context, data) {
                    return data ?? Container();
                  },
                ),
                Expanded(child: _buildDashboardPageBody(context)),
              ],
            ),
          ),
        },
      ],
    );
    return Stack(
      children: [
        Column(
          children: [
            PlexAppBar(
              centerTitle: true,
              backgroundColor: Colors.transparent,
              title: navigationSelectedIndex.first == -1
                  ? Container()
                  : Text(
                      PlexApp
                          .app
                          .dashboardConfig!
                          ._routes[navigationSelectedIndex.first]
                          .title,
                    ),
              leading: (PlexApp.app.dashboardConfig!._routes.isNotEmpty)
                  ? IconButton(
                      icon: const Icon(Icons.menu),
                      onPressed: () {
                        key.currentState?.openDrawer();
                      },
                    )
                  : null,
              actions: [
                Center(
                  child: PlexUserCapsule(
                    compact: !(largeScreen || extLargeScreen),
                  ),
                ),
                if (PlexApp.app.dashboardConfig!.enableNotifications) ...{
                  spaceSmall(),
                  PlexWidget(
                    controller: notificationCountController,
                    createWidget: (context, data) {
                      return Center(
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: MouseRegion(
                            child: Stack(
                              children: [
                                const Center(child: Icon(Icons.notifications)),
                                if (data > 0) ...{
                                  Align(
                                    alignment: Alignment.bottomRight,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10), // Adjust the value to change the roundness
                                      child: Container(
                                        height: 20,
                                        width: 20,
                                        color: Colors.red, // Set the background color of the rounded text box
                                        child: Center(
                                          child: Text(
                                            data.toString(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: PlexFontSize.smallest,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                },
                              ],
                            ),
                            onEnter: (_) {
                              notificationVisibilityController.increment();
                            },
                            onExit: (value) {
                              delay(
                                () => notificationVisibilityController
                                    .decrement(),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                },
                ...() {
                  final List<Widget> overflowItems = <Widget>[
                    ...?PlexApp.app.dashboardConfig!.appbarActions?.call(
                      this,
                      context,
                    ),
                    if (PlexApp.app.useAuthorization)
                      MenuItemButton(
                        onPressed: () {
                          PlexApp.app.logout();
                        },
                        leadingIcon: const Icon(Icons.logout),
                        child: const Text("Logout"),
                      ),
                    if (PlexApp.app.appInfo.versionName != null)
                      MenuItemButton(
                        leadingIcon: const Icon(Icons.code),
                        onPressed: () {
                          PlexApp.app.showAboutDialogue(context);
                        },
                        child: Text(
                          "Version: ${PlexApp.app.appInfo.versionName}",
                        ),
                      ),
                  ];
                  if (overflowItems.isEmpty) return const <Widget>[];
                  return <Widget>[
                    MenuAnchor(
                      menuChildren: overflowItems,
                      builder: (context, controller, child) {
                        return IconButton(
                          onPressed: () {
                            if (controller.isOpen) {
                              controller.close();
                            } else {
                              controller.open();
                            }
                          },
                          icon: const Icon(Icons.more_vert),
                        );
                      },
                    ),
                  ];
                }(),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(PlexDim.medium),
                child: body,
              ),
            ),
          ],
        ),
        PlexWidget(
          controller: notificationVisibilityController,
          createWidget: (context, data) {
            if (data as num <= 0) return Container();
            return Positioned(
              top: 0,
              right: PlexDim.large,
              child: MouseRegion(
                onEnter: (event) {
                  notificationVisibilityController.increment();
                },
                onExit: (event) {
                  notificationVisibilityController.decrement();
                },
                child: Card(
                  margin: const EdgeInsets.all(PlexDim.zero),
                  clipBehavior: Clip.hardEdge,
                  elevation: PlexDim.small,
                  child: Container(
                    // color: Colors.white60,
                    width: 300,
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height - 80 - 80,
                    ),
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (BuildContext context, int index) {
                        var notification = PlexApp.app
                            .getNotifications()[index];
                        return ListTile(
                          title: Text(notification.title),
                          subtitle: Text(notification.details),
                          leading:
                              notification.leadingIcon ??
                              Icon(
                                Icons.notifications,
                                color: context.theme.primaryColor,
                              ),
                          onTap: () {},
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return Container(
                          color: Colors.grey,
                          height: 1,
                          // width: double.maxFinite,
                        );
                      },
                      itemCount: PlexApp.app.getNotifications().length,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
