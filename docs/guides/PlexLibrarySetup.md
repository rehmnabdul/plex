# Library setup

Add **PLEX 2.0.1-beta.14** and host the app with `PlexApp` / `PlexAppInfo`. Theme is always Material 3. Logos live on `PlexAppInfo`; brand colors and density live on `PlexBrandConfig`.

**Interloop Design** is a git-tracked design baseline at the repo root. It is **not** in the published pub package (see `.pubignore`). These guides do not use Interloop branding.

## Source

| Type | Repo path | GitHub (`feature/ui-revamp`) |
| --- | --- | --- |
| `PlexApp`, `PlexAppInfo`, `PlexRoutesPaths` | `lib/plex_package.dart` | [plex_package.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_package.dart) |
| `PlexTheme` | `lib/plex_theme.dart` | [plex_theme.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_theme.dart) |
| `PlexBrandConfig`, `PlexDensity` | `lib/plex_theme/plex_brand_config.dart` | [plex_brand_config.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_theme/plex_brand_config.dart) |
| `PlexThemeData` | `lib/plex_theme/plex_theme_data.dart` | [plex_theme_data.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_theme/plex_theme_data.dart) |
| `PlexRoute` | `lib/plex_route.dart` | [plex_route.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_route.dart) |
| `PlexScrollBehavior` | `lib/plex_scrollview.dart` | [plex_scrollview.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_scrollview.dart) |
| Package metadata | `pubspec.yaml` | [pubspec.yaml](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/pubspec.yaml) |

Example bootstrap: [`example/lib/main.dart`](../../example/lib/main.dart) · [GitHub](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/main.dart)

See also [PlexThemeBrandGuide.md](PlexThemeBrandGuide.md) and [PlexLoginDashboardGuide.md](PlexLoginDashboardGuide.md).

## 1. Add the dependency

In the consuming app `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  plex: 2.0.1-beta.14
```

Then `flutter pub get`.

The package declares Flutter `>=1.17.0`, Dart SDK `>=3.0.0 <4.0.0`, and these platforms in `pubspec.yaml`:

- android
- ios
- linux
- macos
- web
- windows

## 2. Create `PlexAppInfo`

Required fields: `title`, `appLogo`, `initialRoute`.

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_package.dart';

final PlexAppInfo appInfo = PlexAppInfo(
  title: 'Orders',
  appLogo: const Icon(Icons.inventory_2_outlined),
  appLogoDark: const Icon(Icons.inventory_2),
  initialRoute: '/home',
  versionCode: 1,
  versionName: '1.0.0',
);
```

| Field | Required | Notes |
| --- | --- | --- |
| `title` | yes | Application name |
| `appLogo` | yes | Light (and fallback) logo widget |
| `initialRoute` | yes | Must exist on `pages` or `dashboardConfig.dashboardScreens` |
| `appLogoDark` | no | Used when `PlexTheme.isDarkMode(context)` is true |
| `versionCode` / `versionName` | no | About dialog and rail version line |
| `legalese` | no | About dialog |
| `aboutDialogWidgets` | no | Extra About children; only shown when `versionName` is set |

`PlexApp.getLogo(context)` returns `appLogoDark` in dark mode when set, otherwise `appLogo`.

## 3. Host `PlexApp`

`PlexApp` is the root widget. Either `dashboardConfig` **or** `pages` must be non-null. `appInfo.initialRoute` must match a `PlexRoute.route` in that list.

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_theme.dart';

void main() {
  runApp(
    PlexApp(
      appInfo: PlexAppInfo(
        title: 'Orders',
        appLogo: const Icon(Icons.inventory_2_outlined),
        initialRoute: '/home',
      ),
      themeFromColor: PlexTheme.defaultSeedColor,
      brandConfig: const PlexBrandConfig(
        density: PlexDensity.comfortable,
      ),
      pages: [
        PlexRoute(
          route: '/home',
          title: 'Home',
          screen: (context, {data}) => const Scaffold(
            body: Center(child: Text('Home')),
          ),
        ),
      ],
    ),
  );
}
```

`PlexApp` initializes `PlexSp` and injects Material 3 `ThemeData` before the first real frame. `onInitializationComplete` runs after that init.

## 4. Theme seed, brand, Material 3

| `PlexApp` field | Default | Notes |
| --- | --- | --- |
| `themeFromColor` | `PlexTheme.defaultSeedColor` (`#607D8B`) | Material color scheme seed |
| `themeFromImage` | `null` | `ColorScheme.fromImageProvider`. Cannot combine a **non-default** `themeFromColor` with `themeFromImage` |
| `brandConfig` | `null` | Optional `PlexBrandConfig` (colors, `fontFamily`, `PlexDensity`) |
| `forceMaterial3` | `false` | **Deprecated no-op.** Theme is always Material 3 (`useMaterial3: true`) |
| `scrollBehaviour` | `null` | Optional `PlexScrollBehavior` |

`PlexTheme.isMaterial3()` always returns `true`. `PlexTheme.setMaterial3` is a deprecated no-op.

## 5. Authorization and dashboard (optional)

| Field | Default | Constraint |
| --- | --- | --- |
| `useAuthorization` | `false` | If `true`, `loginConfig` is required |
| `loginConfig` | `null` | `PlexLoginConfig` |
| `dashboardConfig` | `null` | `PlexDashboardConfig` with `dashboardScreens` |
| `pages` | `null` | Extra named entries on `GetMaterialApp.routes` when there is no dashboard |
| `unknownRoute` | `null` | 404 `PlexRoute` |
| `onLogout` | `null` | After `PlexApp.app.logout()` |

`PlexRoutesPaths.loginPath` is `"/Login"`. `PlexRoutesPaths.homePath` is `"/Home"`. Your `appInfo.initialRoute` can be any string as long as it exists on the route list (the example app uses `"/home"`).

`GetMaterialApp.initialRoute` is **not** always `appInfo.initialRoute`:

| Condition | First named route |
| --- | --- |
| `useAuthorization == true` | `"/Login"` |
| else if `dashboardConfig != null` | `"/Home"` (the dashboard host) |
| else | `appInfo.initialRoute` |

After login, PLEX navigates to `"/Home"` when a dashboard exists (not to `PlexLoginScreen.nextRoute`). The dashboard then selects the pane whose `route` equals `PlexApp.getInitialPath()`.

Constructor throws if:

- both `dashboardConfig` and `pages` are null
- `initialRoute` is missing from the chosen list
- `useAuthorization` is true and `loginConfig` is null
- a non-default `themeFromColor` is combined with `themeFromImage` (and `PlexTheme.appTheme` is unset)

## 6. Runtime helpers

After construction, `PlexApp.app` is the singleton.

```dart
final PlexUser? user = PlexApp.app.getUser();
PlexApp.app.updateUser(user!);
PlexApp.app.logout(); // clears session, navigates to /Login, calls onLogout
PlexApp.app.showDashboardLoading();
PlexApp.app.hideDashboardLoading();
PlexApp.app.isDashboardLoading();
PlexApp.app.showAboutDialogue(context);
PlexApp.app.updateDashboardUIAlert(null);
PlexApp.app.setNotifications(<PlexNotification>[]);
```

`getInitialPath()` returns the logged-in user's `getInitialPath()` when authorization is on, otherwise `appInfo.initialRoute`.

## Gotchas

- Do not put logos on `PlexBrandConfig`. They stay on `PlexAppInfo`.
- Dashboard screens that already sit inside `PlexDashboardScreen` usually pass `useScaffold: false` on `PlexScreen` so you do not nest a second `Scaffold`.
- `handleMaterialVersionChange` still exists on the dashboard for compile compatibility; Material 2 is gone.

## Example app

[`example/lib/main.dart`](../../example/lib/main.dart) wires `themeFromColor`, `PlexBrandConfig`, `PlexLoginConfig` (`layout: PlexLoginLayout.split`), and `PlexDashboardConfig` with many `PlexRoute`s.
