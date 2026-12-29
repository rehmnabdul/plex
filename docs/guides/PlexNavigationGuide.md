# Plex navigation

Dashboard navigation is owned by `PlexApp`. These widgets are the building blocks: app bar, rail, and highlight badge.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_widgets/plex_app_bar.dart';
import 'package:plex/plex_widgets/plex_navigation_rail.dart';
import 'package:plex/plex_widgets/plex_highlight_widget.dart';
```

## `PlexAppBar`

`PlexAppBar` implements `PreferredSizeWidget` and can replace `AppBar`.

```dart
Scaffold(
  appBar: PlexAppBar(
    title: const Text('Orders'),
    actions: [
      IconButton(icon: const Icon(Icons.refresh), onPressed: reload),
    ],
  ),
  body: body,
)
```

## `PlexNavigationRail`

The dashboard already hosts a rail. Use the widget directly for a standalone preview or a custom shell.

```dart
PlexNavigationRail(
  destinations: [
    PlexRoute(
      route: '/home',
      title: 'Home',
      screen: (context, {dynamic data}) => const HomeScreen(),
    ),
  ],
  selectedDestination: 0,
  onSelectDestination: (index) {},
  extended: true,
)
```

The rail reads `PlexApp.app.dashboardConfig` for logo height and version. Give it a bounded height, or place it in a scroll view. When height is finite, the rail scrolls.

`PlexRoute.category` groups rail items. `tag` draws a highlight badge.

## `PlexHighlightWidget`

```dart
PlexHighlightWidget(
  alignment: Alignment.topRight,
  child: const Icon(Icons.notifications),
)
```

`alignment` must be one of the four corners.

## Example app

Gallery: **Navigation → PlexAppBar** (`/navigation/app-bar`), **PlexNavigationRail** (`/navigation/rail`), **PlexHighlightWidget** (`/navigation/highlight`).

## Gotchas

- A standalone rail still paints the dashboard logo and version from `PlexDashboardConfig`.
- Compact dashboards use the first four destinations as bottom navigation unless `disableBottomNavigation` is true.
