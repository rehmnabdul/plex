# Plex application initialization

`PlexApp` is the root widget for a Plex application. It wires theme, routing, optional login, and the dashboard shell.

The gallery app in [`example/lib/app/gallery_app.dart`](../../example/lib/app/gallery_app.dart) is the reference setup: login first, then catalog home.

## Import

On Plex 1.0.6 and later, app UI code uses `package:material_ui`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_screens/plex_login_screen.dart';
import 'package:plex/plex_user.dart';
```

`PlexApp` initializes `PlexSp` itself. Call `WidgetsFlutterBinding.ensureInitialized()` in `main` before `runApp`.

## Minimal app

Either `dashboardConfig` or `pages` is required. `appInfo.initialRoute` must exist in that list.

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    PlexApp(
      appInfo: PlexAppInfo(
        title: 'My Enterprise App',
        appLogo: const Icon(Icons.business),
        initialRoute: '/home',
        versionName: 'v1.0.0',
      ),
      dashboardConfig: PlexDashboardConfig(
        dashboardScreens: [
          PlexRoute(
            route: '/home',
            title: 'Home',
            screen: (context, {dynamic data}) => const HomeScreen(),
          ),
        ],
      ),
    ),
  );
}
```

## `PlexAppInfo`

| Field | Notes |
| --- | --- |
| `title` | Application name in the dashboard |
| `appLogo` / `appLogoDark` | Logo widgets. Dark falls back to `appLogo` |
| `initialRoute` | First dashboard or pages route |
| `versionCode` / `versionName` | Shown on the rail and About dialog |
| `legalese` / `aboutDialogWidgets` | About dialog extras. About needs `versionName` |

## Dashboard vs stacked pages

`PlexDashboardConfig.dashboardScreens` are the rail / bottom-nav destinations. The first four destinations appear in the compact bottom bar.

`pages` are stacked routes outside the dashboard body. Mark a dashboard route `external: true` to push it on the stack instead of swapping the dashboard body.

```dart
PlexApp(
  appInfo: appInfo,
  dashboardConfig: PlexDashboardConfig(
    dashboardScreens: dashboardRoutes,
    useBackground: true,
    enableNotifications: true,
    showThemePresetSwitch: true,
    showDensitySwitch: true,
  ),
  pages: [
    PlexRoute(
      route: '/details',
      title: 'Details',
      screen: (context, {dynamic data}) => const DetailsScreen(),
    ),
  ],
  unknownRoute: PlexRoute(
    route: '/404',
    title: 'Not found',
    screen: (context, {dynamic data}) => const NotFoundScreen(),
  ),
)
```

Useful dashboard flags: `showThemeSwitch`, `showBrightnessSwitch`, `showThemePresetSwitch`, `showDensitySwitch`, `showAnimationSwitch`, `disableNavigationRail`, `disableBottomNavigation`, `hideNavigationRailLogo`.

## Authorization

Set `useAuthorization: true` and provide `loginConfig`. Unauthenticated users land on `/Login`. After login, Plex stores the user JSON in `PlexSp` and opens `PlexUser.getInitialPath()` or `appInfo.initialRoute`.

```dart
class AppUser extends PlexUser {
  AppUser({required this.email, required this.userName});

  final String email;
  final String userName;

  factory AppUser.fromJson(Map<String, dynamic> map) {
    return AppUser(
      email: map['email'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
    );
  }

  @override
  String getLoggedInEmail() => email;

  @override
  String getLoggedInUsername() => userName;

  @override
  String getLoggedInFullName() => userName;

  @override
  List<String>? getLoggedInRules() => null;

  @override
  Map<String, dynamic> toJson() => {'email': email, 'userName': userName};

  @override
  String? getInitialPath() => '/home';
}

PlexLoginConfig(
  debugUsername: 'DebugUser',
  debugPassword: 'DebugPassword',
  onLogin: (context, email, password) async {
    return AppUser(email: email, userName: email);
  },
  userFromJson: AppUser.fromJson,
)
```

`PlexUser` must implement identity getters, `toJson()`, and optionally `getPictureUrl()`, `getLoggedInRules()`, and `getInitialPath()`.

Logout: `PlexApp.app.logout()`. Current user: `PlexApp.app.getUser()`.

## Theme at startup

```dart
PlexApp(
  themeFromColor: PlexThemePresets.cyan.seed,
  initialThemePresetId: PlexThemePresets.cyan.id,
  brandConfig: const PlexBrandConfig(density: PlexDensity.comfortable),
  onInitializationComplete: () {
    PlexTheme.appTextTheme = GoogleFonts.outfitTextTheme();
  },
  ...
)
```

Use either `themeFromColor` or `themeFromImage`, not both, unless you also set `PlexTheme.appTheme`. Runtime preset, seed, brightness, and density persist through `PlexTheme`. Themes always use Material 3. Details: [`PlexThemeGuide.md`](PlexThemeGuide.md).

## Lifecycle callbacks

| Callback | When |
| --- | --- |
| `onInitializationComplete` | After `PlexSp` init and theme restore |
| `onLogout` | After the session is cleared |

Register DI before `runApp` if screens resolve services during first build. See [`PlexMvvmDiGuide.md`](PlexMvvmDiGuide.md).

## Gallery reference

[`example/lib/main.dart`](../../example/lib/main.dart) registers a tagged singleton, then runs [`buildGalleryApp()`](../../example/lib/app/gallery_app.dart). Login uses any credentials. After login the catalog route is `/catalog`.

## Gotchas

- `dashboardConfig` and `pages` cannot both be null.
- `useAuthorization: true` requires `loginConfig`.
- Apps on 1.0.6+ should import `package:material_ui/material_ui.dart`. Flutter `ThemeData` and `material_ui` `ThemeData` are distinct types.
- `PlexRoute.screen` receives `{dynamic data}` for stacked navigation arguments.
