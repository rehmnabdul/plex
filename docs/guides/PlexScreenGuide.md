# Screens, views, and routes

`PlexScreen` is a full-page `StatefulWidget` with optional `Scaffold`, background, loaders, and size flags. `PlexView` is a lighter stack (body + loader only). Routes are `PlexRoute` instances on either `PlexApp.pages` or `PlexDashboardConfig.dashboardScreens`.

**Interloop Design** is not in the pub package.

## Source

| Type | Repo path | GitHub (`feature/ui-revamp`) |
| --- | --- | --- |
| `PlexScreen`, `PlexState` | `lib/plex_screens/plex_screen.dart` | [plex_screen.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_screens/plex_screen.dart) |
| `PlexView`, `PlexViewState` | `lib/plex_screens/plex_view.dart` | [plex_view.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_screens/plex_view.dart) |
| `PlexRoute` | `lib/plex_route.dart` | [plex_route.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_route.dart) |
| `PlexMenu` | `lib/plex_menu.dart` | [plex_menu.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_menu.dart) |
| `PlexDashboardConfig` | `lib/plex_screens/plex_dashboard_screen.dart` (part of `plex_package.dart`) | [plex_dashboard_screen.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_screens/plex_dashboard_screen.dart) |
| `PlexLoadingEnum` | `lib/plex_widgets/loading/plex_loading_enum.dart` | [plex_loading_enum.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/loading/plex_loading_enum.dart) |
| `PlexLoaderV1` | `lib/plex_widgets/loading/plex_loader_v1.dart` | [plex_loader_v1.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/loading/plex_loader_v1.dart) |
| `PlexLoaderV2` | `lib/plex_widgets/loading/plex_loader_v2.dart` | [plex_loader_v2.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/loading/plex_loader_v2.dart) |
| `PlexBackground`, `PlexBackgroundType` | `lib/plex_widgets/plex_backgrounds/plex_background.dart` | [plex_background.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_backgrounds/plex_background.dart) |

Example screens:

- [`example/lib/screens/home_screen.dart`](../../example/lib/screens/home_screen.dart) — `FormUsageScreen extends PlexScreen` (`useScaffold: false`)
- [`example/lib/screens/second_screen.dart`](../../example/lib/screens/second_screen.dart) — `UpdatableScreen` + `PlexViewModel`
- [`example/lib/screens/home_overview_screen.dart`](../../example/lib/screens/home_overview_screen.dart) — dashboard home (plain `StatelessWidget`)
- [`example/lib/screens/example_routes.dart`](../../example/lib/screens/example_routes.dart)

## 1. `PlexScreen` vs `PlexView`

| | `PlexScreen` / `PlexState` | `PlexView` / `PlexViewState` |
| --- | --- | --- |
| Scaffold | `useScaffold` default `true` | none |
| Background | `useBackground` default `false`, `backgroundType` default `PlexBackgroundType.neoGlass` | none |
| Loader overlay | yes, color `0x80000000` | yes, `loadingBackground` default `Color(0x80000000)` |
| AppBar / drawer / bottom nav hooks | `buildAppBar`, `buildSideNavigation`, `buildBottomNavigation` (default `null`) | none |
| Size flags | `smallScreen`, `mediumScreen`, `largeScreen`, `extLargeScreen` | none |
| Route arguments | `getArguments<AT>()` | none |
| Tabs | `getNoOfTabs()` / `getTabBar()` | none |

Inside `PlexDashboardScreen`, pass `useScaffold: false` so the dashboard owns chrome.

`PlexBackgroundType` has a single value: `neoGlass`.

## 2. Minimal `PlexScreen`

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_screens/plex_screen.dart';
import 'package:plex/plex_widgets/loading/plex_loading_enum.dart';

class OrdersScreen extends PlexScreen {
  const OrdersScreen({super.key}) : super(useScaffold: false);

  @override
  PlexState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends PlexState<OrdersScreen> {
  @override
  PlexLoadingEnum loadingType() => PlexLoadingEnum.version2;

  @override
  Widget buildBody() {
    return Center(
      child: FilledButton(
        onPressed: () async {
          showLoading();
          await Future<void>.delayed(const Duration(milliseconds: 400));
          hideLoading();
        },
        child: const Text('Reload'),
      ),
    );
  }
}
```

Loader API (both screen and view):

- `showLoading()` increments a counter
- `hideLoading({bool force = false})` decrements; `force: true` zeros the counter
- `isLoading()` is true while the count is greater than 0

`loadingType()` default is `PlexLoadingEnum.version2` (`PlexLoaderV2`). Override to `PlexLoadingEnum.version1` for `PlexLoaderV1`.

`toast` / `toastDelayed` on `PlexState` are **deprecated**. Use `context.showMessage` / `context.showMessageDelayed`.

## 3. Minimal `PlexView`

Use when you only need a body plus the same loading overlay (no scaffold).

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_screens/plex_view.dart';

class OrdersPanel extends PlexView {
  const OrdersPanel({super.key});

  @override
  PlexViewState<OrdersPanel> createState() => _OrdersPanelState();
}

class _OrdersPanelState extends PlexViewState<OrdersPanel> {
  @override
  Widget buildBody() => const Center(child: Text('Orders'));
}
```

## 4. Built-in tabs on `PlexScreen`

If `getNoOfTabs() > 0`:

1. Override `getTabBar()` (throws if null).
2. `buildBody()` **must** return a `TabBarView`.

For new tab UIs inside a body, prefer `PlexTabs` ([PlexWidgetsGuide.md](PlexWidgetsGuide.md)) instead of `PlexScreen.getTabBar`.

## 5. `PlexRoute`

```dart
PlexRoute({
  required this.route,
  required this.title,
  required this.screen,
  this.external = false,
  this.logo,
  this.selectedLogo,
  this.category = "Menu",
  this.rule,
  this.shortTitle,
  this.tag,
  this.tagDescription,
  this.tagBgColor,
  this.tagTextColor,
});
```

`screen` signature: `Widget Function(BuildContext context, {dynamic data})`.

`external: true` pushes the screen on the navigator stack instead of swapping the dashboard body.

`PlexMenu` (`lib/plex_menu.dart`) is only `title` + optional `icon`. Dashboard chrome uses `PlexRoute`, not `PlexMenu`.

`rule` filters the route against `PlexUser.getLoggedInRules()`.

## 6. Dashboard routes vs `pages`

**Dashboard** (example app):

```dart
dashboardConfig: PlexDashboardConfig(
  dashboardScreens: [
    PlexRoute(
      route: '/home',
      category: 'Overview',
      title: 'Home',
      shortTitle: 'Home',
      logo: const Icon(Icons.home_outlined),
      selectedLogo: const Icon(Icons.home),
      screen: (context, {data}) => const HomeOverviewScreen(),
    ),
  ],
)
```

**Pages-only app** (no dashboard): pass `pages:` on `PlexApp` with the same `PlexRoute` shape. `initialRoute` must match one `route`.

Navigate inside the dashboard with `PlexDashboardConfig.navigateOnDashboard(index, {data})`. Use `Plex.toNamed` / `Plex.offAndToNamed` for named GetX routes ([PlexViewModelGuide.md](PlexViewModelGuide.md)).

## 7. Screen size flags

`PlexState.didChangeDependencies` sets:

- `smallScreen` / `mediumScreen` / `largeScreen` / `extLargeScreen`

from `isSmallScreen` / `isMediumScreen` / `isLargeScreen` / `isExtLargeScreen` in `plex_utils`.

## Gotchas

- `setState` on `PlexState` no-ops if `!mounted`.
- `getArguments<AT>()` reads `ModalRoute.of(context)!.settings.arguments`.
- Dashboard loading is separate: `PlexApp.app.showDashboardLoading()`.
