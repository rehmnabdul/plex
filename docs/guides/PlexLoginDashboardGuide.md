# Plex Login and Dashboard Guide

Package version: **2.0.1-beta.14**

This guide covers `PlexLoginConfig` / `PlexLoginScreen`, `PlexDashboardConfig` / `PlexDashboardScreen`, `PlexNavigationRail`, `PlexAppBar`, `PlexUser`, and how `PlexApp` wires login and dashboard together. Every constructor, default, and field below is taken from `lib/` on branch `feature/ui-revamp`. Do not invent extra APIs.

**Interloop Design is not in the pub package.** The `Interloop Design/` folder may exist in git as a reference; it is omitted from the published archive (`.pubignore`). Do not treat it as a runtime dependency, import, or branding source. Login copy in source refers to a generic split layout (brand panel + form), not third-party branding.

Working setup: `example/lib/main.dart`.

---

## Documented types and source paths

| Type | Repo-relative path | GitHub (`feature/ui-revamp`) |
| --- | --- | --- |
| `PlexLoginLayout`, `PlexLoginConfig`, `PlexLoginScreen` | `lib/plex_screens/plex_login_screen.dart` | [plex_login_screen.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_screens/plex_login_screen.dart) |
| `PlexDashboardConfig`, `PlexDashboardScreen` | `lib/plex_screens/plex_dashboard_screen.dart` (part of `plex_package.dart`) | [plex_dashboard_screen.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_screens/plex_dashboard_screen.dart) |
| `PlexNavigationRail`, `PlexNavigationRailItem`, `PlexNavigationRailItemType` | `lib/plex_widgets/plex_navigation_rail.dart` | [plex_navigation_rail.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_navigation_rail.dart) |
| `PlexAppBar` | `lib/plex_widgets/plex_app_bar.dart` | [plex_app_bar.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_app_bar.dart) |
| `PlexUser`, `PlexDemoUser` | `lib/plex_user.dart` | [plex_user.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_user.dart) |
| `PlexApp`, `PlexAppInfo`, `PlexRoutesPaths`, `PlexNotification` | `lib/plex_package.dart` | [plex_package.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_package.dart) |
| `PlexRoute` | `lib/plex_route.dart` | [plex_route.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_route.dart) |
| `PlexScreen`, `PlexState` | `lib/plex_screens/plex_screen.dart` | [plex_screen.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_screens/plex_screen.dart) |
| `PlexBackgroundType` | `lib/plex_widgets/plex_backgrounds/plex_background.dart` | [plex_background.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_backgrounds/plex_background.dart) |

Example app:

| File | Repo-relative path | GitHub |
| --- | --- | --- |
| Login + dashboard `PlexApp` setup | `example/lib/main.dart` | [main.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/main.dart) |
| Route constants | `example/lib/screens/example_routes.dart` | [example_routes.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/screens/example_routes.dart) |
| First dashboard pane | `example/lib/screens/home_overview_screen.dart` | [home_overview_screen.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/screens/home_overview_screen.dart) |
| Nested `PlexScreen` (`useScaffold: false`) | `example/lib/screens/home_screen.dart` | [home_screen.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/screens/home_screen.dart) |
| Nested `PlexScreen` (`useScaffold: false`) | `example/lib/screens/second_screen.dart` | [second_screen.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/screens/second_screen.dart) |
| `exampleNavigate` → `navigateOnDashboard` | `example/lib/screens/example_chrome.dart` | [example_chrome.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/screens/example_chrome.dart) |

Screens and routes in more detail: [PlexScreenGuide.md](PlexScreenGuide.md).

---

## 1. How login and dashboard work with `PlexApp`

Source: `lib/plex_package.dart`

### Step 1 — Construct `PlexApp`

Relevant constructor parameters:

```dart
PlexApp({
  super.key,
  required this.appInfo,
  this.dashboardConfig,
  this.pages,
  this.themeFromColor = PlexTheme.defaultSeedColor,
  this.themeFromImage,
  this.unknownRoute,
  this.useAuthorization = false,
  this.customDrawerHeader,
  this.generateDrawerNavigationButton,
  this.loginConfig,
  this.onInitializationComplete,
  this.onLogout,
  this.forceMaterial3 = false, // deprecated; Material 2 is not supported
  this.brandConfig,
  this.scrollBehaviour,
});
```

Rules enforced in the constructor:

1. Either `dashboardConfig` or `pages` must be provided (not both null).
2. If `pages` is null, `dashboardConfig.dashboardScreens` must contain `appInfo.initialRoute`.
3. If `dashboardConfig` is null, `pages` must contain `appInfo.initialRoute`.
4. If `useAuthorization` is `true`, `loginConfig` **must** be non-null (`"loginConfig" should be unimplemented` is the throw message in source).

### Step 2 — Initial route after init

When initialization finishes, `GetMaterialApp.initialRoute` is:

| Condition | Initial route |
| --- | --- |
| `useAuthorization == true` | `PlexRoutesPaths.loginPath` (`"/Login"`) |
| else if `dashboardConfig != null` | `PlexRoutesPaths.homePath` (`"/Home"`) |
| else | `appInfo.initialRoute` |

### Step 3 — Built-in named routes

| Condition | Route name | Widget |
| --- | --- | --- |
| `useAuthorization` | `/Login` | `PlexLoginScreen(loginConfig:, nextRoute: appInfo.initialRoute, useScaffold: true, useBackground: loginConfig.useBackground, backgroundType: loginConfig.backgroundType)` |
| `dashboardConfig != null` | `/Home` | `PlexDashboardScreen(handleBrightnessChange, handleMaterialVersionChange, useScaffold: true, useBackground: dashboardConfig.useBackground, backgroundType: dashboardConfig.backgroundType)` |
| dashboard routes with `external: true` | that `PlexRoute.route` | `page.screen.call(context)` |
| `pages` non-empty | each `PlexRoute.route` | `page.screen.call(context)` |

`nextRoute` is passed into `PlexLoginScreen` but a successful login navigates with:

```dart
Plex.offAndToNamed(
  PlexApp.app.dashboardConfig != null
      ? PlexRoutesPaths.homePath
      : PlexApp.app.appInfo.initialRoute,
);
```

So with a dashboard, login always goes to **`/Home`**, not to `nextRoute`.

### Step 4 — Session

- `PlexUser.save()` writes JSON to `PlexSp.loggedInUser`.
- `PlexApp.getUser()` reads that key and calls `loginConfig.userFromJson`.
- `PlexApp.logout()` clears the key, navigates to `/Login`, and calls `onLogout`.
- If the user is already stored when login `initState` runs, login immediately `Plex.offAndToNamed(PlexRoutesPaths.homePath)`.

### Step 5 — Dashboard session and rules

On `PlexDashboardScreen.initState`:

1. `user = PlexApp.app.getUser()`.
2. If `useAuthorization && user == null` → `logout()`.
3. Filter `dashboardScreens` by `PlexRoute.rule` vs `user.getLoggedInRules()`.
4. If no routes remain → delayed `logout()`.
5. Select the pane whose `route` equals `PlexApp.app.getInitialPath()` (user `getInitialPath()` if authorization is on, else `appInfo.initialRoute`); if not found, index `0`.

`getInitialPath()` on `PlexApp`:

```dart
String getInitialPath() {
  if (useAuthorization) {
    return getUser()?.getInitialPath() ?? appInfo.initialRoute;
  }
  return appInfo.initialRoute;
}
```

The example `AppUser.getInitialPath()` returns `Routes.home` (`"/home"`).

---

## 2. Login layout — default is `PlexLoginLayout.split`

Source: `lib/plex_screens/plex_login_screen.dart`

```dart
/// Login page chrome. [split] is the package default
/// (without third-party branding). Pass [centered] to keep the historic card.
enum PlexLoginLayout {
  split,
  centered,
}
```

**Default layout is `PlexLoginLayout.split`.** It is not `centered`. `PlexLoginConfig` sets:

```dart
this.layout = PlexLoginLayout.split,
```

| Value | Behavior |
| --- | --- |
| `PlexLoginLayout.split` | Default. Wide layouts: brand panel (left) + form (right). On `smallScreen` (`width < 600`), the brand panel is omitted and the form shows the logo. Widget key: `PlexLoginScreen.splitLayoutKey` (`Key('plex-login-split')`). |
| `PlexLoginLayout.centered` | Historic centered card (`maxWidth: 350`), logo above fields. Widget key: `PlexLoginScreen.centeredLayoutKey` (`Key('plex-login-centered')`). |

There is **no** separate boolean named `centered`. You select centered layout with:

```dart
layout: PlexLoginLayout.centered,
```

If `createWidget` is non-null, **both** layouts are skipped and that widget is the entire body.

---

## 3. `PlexLoginConfig` — all fields

Constructor:

```dart
PlexLoginConfig({
  required this.onLogin,
  required this.userFromJson,
  this.additionalWidgetsTop,
  this.additionalWidgetsAboveLoginButton,
  this.additionalWidgetsBottom,
  this.debugUsername,
  this.debugPassword,
  this.username,
  this.password,
  this.passwordMinLength,
  this.passwordMaxLength,
  this.createWidget,
  this.useBackground = false,
  this.backgroundType = PlexBackgroundType.neoGlass,
  this.layout = PlexLoginLayout.split,
  this.brandHeadline,
  this.brandSubtitle,
  this.brandFooter,
  this.formTitle,
  this.formHint,
});
```

| Field | Type | Default | Role |
| --- | --- | --- | --- |
| `onLogin` | `Future<PlexUser?> Function(BuildContext context, String email, String password)` | required | Called on Login. Non-null result is saved and the user is routed onward. |
| `userFromJson` | `PlexUser Function(Map<String, dynamic> userData)` | required | Rebuilds the user from `PlexSp.loggedInUser` JSON |
| `additionalWidgetsTop` | `Widget Function(BuildContext)?` | `null` | Slot above logo / form heading |
| `additionalWidgetsAboveLoginButton` | `Widget Function(BuildContext)?` | `null` | Slot above the Login button |
| `additionalWidgetsBottom` | `Widget Function(BuildContext)?` | `null` | Slot below recent logins |
| `debugUsername` | `String?` | `null` | In **debug** builds, pre-fills username when non-null |
| `debugPassword` | `String?` | `null` | Debug pre-fill password |
| `username` | `String?` | `null` | Release (or when debug username is null) pre-fill |
| `password` | `String?` | `null` | Matching pre-fill password |
| `passwordMinLength` | `int?` | `null` | Stored on the config. **`_loginAction` does not read this field.** |
| `passwordMaxLength` | `int?` | `null` | Passed to the password `PlexFormFieldInput` as `maxInputLength` |
| `createWidget` | `Widget Function(BuildContext)?` | `null` | If set, replaces the built-in login UI entirely |
| `useBackground` | `bool` | `false` | Copied onto `PlexLoginScreen.useBackground` by `PlexApp` |
| `backgroundType` | `PlexBackgroundType` | `PlexBackgroundType.neoGlass` | Copied onto `PlexLoginScreen` |
| `layout` | `PlexLoginLayout` | **`PlexLoginLayout.split`** | Split vs centered |
| `brandHeadline` | `String?` | `null` | Split brand panel title; falls back to `PlexAppInfo.title` |
| `brandSubtitle` | `String?` | `null` | Split brand panel supporting line; omitted when null |
| `brandFooter` | `String?` | `null` | Split brand panel footer; falls back to `versionName` |
| `formTitle` | `String?` | `null` | Split-layout form heading; UI falls back to `'Sign in'` |
| `formHint` | `String?` | `null` | Muted line under `formTitle`; omitted when null |

Built-in form fields (when `createWidget` is null): Username / Email, Password, Remember User checkbox, Login button, optional recent logins (up to 3 remembered users), version text.

### `PlexLoginScreen` constructor

```dart
const PlexLoginScreen({
  super.key,
  super.useScaffold,
  super.useBackground,
  super.backgroundType,
  required this.loginConfig,
  required this.nextRoute,
});
```

`PlexApp` always constructs it with `useScaffold: true`. Static keys: `splitLayoutKey`, `centeredLayoutKey`, `brandPanelKey`.

---

## 4. `PlexUser`

Source: `lib/plex_user.dart`

```dart
abstract mixin class PlexUser {
  String? getInitialPath() => null;
  String? getPictureUrl() => null;
  String getLoggedInUsername();
  String getLoggedInEmail();
  String getLoggedInFullName();
  String getInitials() { /* first letters of getLoggedInFullName() */ }
  List<String>? getLoggedInRules();
  Map<String, dynamic> toJson();
  save() { /* jsonEncode(toJson()) → PlexSp.loggedInUser */ }
}
```

`PlexDemoUser` is a stub implementation in the same file.

The example defines `AppUser extends PlexUser` in `example/lib/main.dart` with `fromJson` / `toJson`, picture URL, and `getInitialPath() => Routes.home`.

`getLoggedInRules()` is used to filter dashboard routes that set `PlexRoute.rule`. If `rule` is null, the route is always kept. If the user is null, routes are kept. If the user’s rules list is empty, a routed-with-rule item is dropped.

---

## 5. `PlexDashboardConfig` — all constructor fields and defaults

Source: `lib/plex_screens/plex_dashboard_screen.dart`

```dart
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
  this.showMaterialSwitch = true,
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
});
```

There is **no search field**, **no search callback**, and **no drawer-disable flag** on this class. Do not document a search API.

| Field | Type | Default | Role |
| --- | --- | --- | --- |
| `dashboardScreens` | `List<PlexRoute>` | required | Rail / drawer / bottom-nav destinations |
| `appbarActions` | `List<MenuItemButton> Function(PlexState<PlexScreen> state, BuildContext context)?` | `null` | Extra items in the AppBar overflow `MenuAnchor` (inserted before Logout / Version) |
| `disableExpandNavigationRail` | `bool` | `false` | If `true`, rail stays collapsed even on large screens |
| `disableNavigationRail` | `bool` | `false` | Hides the left **rail**. **Drawer stays available.** |
| `disableBottomNavigation` | `bool` | `false` | Hides the **bottom** `NavigationBar`. **Drawer stays available.** |
| `enableNotifications` | `bool` | `false` | Shows the notifications icon in the AppBar; hover panel lists `PlexApp.getNotifications()` |
| `showAnimationSwitch` | `bool` | `true` | Overflow submenu to enable/disable Plex animations |
| `showThemeSwitch` | `bool` | `true` | Theme overflow submenu is shown only if **both** `showThemeSwitch` **and** `showBrightnessSwitch` are true |
| `showBrightnessSwitch` | `bool` | `true` | See above; brightness dialog (system / dark / light) |
| `showMaterialSwitch` | `bool` | `true` | **Deprecated no-op.** Theme is always Material 3; this flag is ignored. |
| `navigationRailElevation` | `double?` | `null` | Card elevation around the rail; dashboard uses `?? 0` |
| `navigationRailBackgroundColor` | `Color?` | `null` | Rail card color; falls back to theme `surfaceCard` |
| `hideNavigationRailLogo` | `bool` | `false` | Hide logo block at the top of `PlexNavigationRail` |
| `hideNavigationRailLogoWidth` | `double` | `double.maxFinite` | Logo box width |
| `hideNavigationRailLogoHeight` | `double` | `100` | Logo box height |
| `hideNavigationRailVersionInfo` | `bool` | `false` | Hide version text under the logo |
| `navigationRailTopWidgets` | `List<Widget> Function(PlexState<PlexScreen>, BuildContext)?` | `null` | Widgets below logo/version, above destinations |
| `navigationRailBottomWidgets` | `List<Widget> Function(PlexState<PlexScreen>, BuildContext)?` | `null` | Widgets below destinations |
| `useBackground` | `bool` | `false` | Passed through to `PlexDashboardScreen` |
| `backgroundType` | `PlexBackgroundType` | `PlexBackgroundType.neoGlass` | Passed through to `PlexDashboardScreen` |

Other members (not constructor params):

| Member | Role |
| --- | --- |
| `dashboardAlertUiController` | `PlexWidgetController<Widget?>` — set via `PlexApp.updateDashboardUIAlert` |
| `buildContext` | Set from dashboard `buildBody` |
| `navigateOnDashboard(int index, {dynamic data})` | Select a pane by index; throws `"Invalid Screen Index"` if out of range |
| `onNavigation` | Wired by dashboard `initState` to `setState` the selected index |
| `indexOfRoute(String route)` | Index in the **filtered** `_routes` list |

`PlexDashboardScreen` constructor (you normally do not call this; `PlexApp` does):

```dart
const PlexDashboardScreen(
  this.handleBrightnessChange,
  this.handleMaterialVersionChange, {
  super.key,
  super.useScaffold,
  super.useBackground,
  super.backgroundType,
});
```

Positional: `Function(ThemeMode mode) handleBrightnessChange`, `Function() handleMaterialVersionChange`.

---

## 6. Rail vs drawer vs bottom bar vs AppBar

All of these are implemented **inside** `PlexDashboardScreen`. Flags only hide rail or bottom bar; they do not remove the drawer or AppBar.

### AppBar (always built)

`buildAppBar()` returns a `PlexAppBar` with:

- `centerTitle: true`
- `elevation: 0`
- `toolbarHeight: PlexLayout.topbarHeight` (64)
- Title = selected route’s `title`
- Leading hamburger → `key.currentState?.openDrawer()`
- Actions: user chip (if `useAuthorization`), optional notifications, overflow `MenuAnchor` (animations, theme/brightness, `appbarActions`, Logout, Version)

There is no config flag to hide this AppBar.

### Drawer (`NavigationDrawer`)

`buildSideNavigation()` always returns a `NavigationDrawer`. Header is `PlexApp.customDrawerHeader?.call()` or the default logo + version block. Destinations are grouped by `PlexRoute.category`. Optional `PlexApp.generateDrawerNavigationButton` can replace each destination widget (do not attach your own `onClick`; Plex handles selection).

Selecting an `external: true` route calls `Plex.toNamed(route.route)` instead of swapping the pane.

### Navigation rail

Shown when **all** of:

- `!disableNavigationRail`
- `!smallScreen` (width ≥ 600)
- `_routes.isNotEmpty`

`extended` is true when `!disableExpandNavigationRail && (largeScreen || extLargeScreen)` (width ≥ 900).

On `PlexBackgroundType.neoGlass` with `useBackground`, the rail is wrapped in `PlexCardGlassEffect`; otherwise `PlexCard`.

### Bottom navigation

Shown when **all** of:

- `!disableBottomNavigation`
- `smallScreen` (width < 600)
- `_routes.length > 1`

At most `maxBottomNavDestinations` (4) destinations; extras go into a `MenuAnchor`. Labels use `shortTitle ?? title`.

---

## 7. `PlexNavigationRail` usage

Source: `lib/plex_widgets/plex_navigation_rail.dart`

Constructor:

```dart
const PlexNavigationRail({
  super.key,
  required this.destinations,
  required this.selectedDestination,
  required this.onSelectDestination,
  this.extended = true,
  this.backgroundColor = Colors.transparent,
  this.topWidgets,
  this.bottomWidgets,
});
```

| Parameter | Type | Default | Role |
| --- | --- | --- | --- |
| `destinations` | `List<PlexRoute>` | required | Items (and categories when `extended`) |
| `selectedDestination` | `int` | required | Selected index |
| `onSelectDestination` | `Function(int index)` | required | Called on item tap (non-external) |
| `extended` | `bool` | `true` | Expanded labels, category headers, tags |
| `backgroundColor` | `Color` | `Colors.transparent` | Container color |
| `topWidgets` | `List<Widget>?` | `null` | Below logo/version |
| `bottomWidgets` | `List<Widget>?` | `null` | Below destination list |

**Not constructor parameters** (instance fields with fixed values):

- `minWidth = PlexLayout.railCollapsed` (**90**, not the 76 sidebar token)
- `maxWidth = PlexLayout.railExpanded` (**260**, not the 264 sidebar token)

The rail reads `PlexApp.app.dashboardConfig` for logo / version visibility. Logo keys: `PlexNavigationRail.logoKey`, `PlexNavigationRail.versionKey`.

Dashboard usage (simplified from source):

```dart
PlexNavigationRail(
  topWidgets: PlexApp.app.dashboardConfig!.navigationRailTopWidgets
      ?.call(this, context),
  bottomWidgets: PlexApp.app.dashboardConfig!.navigationRailBottomWidgets
      ?.call(this, context),
  extended: !PlexApp.app.dashboardConfig!.disableExpandNavigationRail &&
      (largeScreen || extLargeScreen),
  backgroundColor: Colors.transparent,
  selectedDestination: navigationSelectedIndex.first,
  destinations: PlexApp.app.dashboardConfig!._routes,
  onSelectDestination: (index) { /* setState selected index */ },
)
```

External routes show a launch icon and call `Plex.toNamed`. Tags use `PlexRoute.tag` / `tagDescription` / `tagBgColor` / `tagTextColor`.

---

## 8. `PlexAppBar` usage

Source: `lib/plex_widgets/plex_app_bar.dart`

Implements `PreferredSizeWidget`. Constructor:

```dart
const PlexAppBar({
  super.key,
  this.leading,
  this.automaticallyImplyLeading = true,
  this.title,
  this.actions,
  this.flexibleSpace,
  this.bottom,
  this.elevation,
  this.backgroundColor,
  this.foregroundColor,
  this.shadowColor,
  this.surfaceTintColor,
  this.shape,
  this.toolbarHeight,
  this.leadingWidth,
  this.centerTitle,
  this.titleSpacing,
  this.iconTheme,
  this.actionsIconTheme,
  this.systemOverlayStyle,
  this.primary = true,
});
```

| Parameter | Type | Default | Role |
| --- | --- | --- | --- |
| `leading` | `Widget?` | `null` | Leading widget |
| `automaticallyImplyLeading` | `bool` | `true` | If no `leading`: drawer menu, else `BackButton` if can pop |
| `title` | `Widget?` | `null` | Title |
| `actions` | `List<Widget>?` | `null` | Trailing actions |
| `flexibleSpace` | `Widget?` | `null` | Behind the toolbar |
| `bottom` | `PreferredSizeWidget?` | `null` | Below the toolbar; added to `preferredSize` |
| `elevation` | `double?` | `null` | Falls back to `AppBarTheme.elevation` then `0` |
| `backgroundColor` | `Color?` | `null` | Theme fallback |
| `foregroundColor` | `Color?` | `null` | Title / icon color fallback |
| `shadowColor` | `Color?` | `null` | Theme fallback |
| `surfaceTintColor` | `Color?` | `null` | Theme fallback |
| `shape` | `ShapeBorder?` | `null` | Theme fallback |
| `toolbarHeight` | `double?` | `null` | Else theme, else `PlexLayout.topbarHeight` (64) |
| `leadingWidth` | `double?` | `null` | Leading slot width |
| `centerTitle` | `bool?` | `null` | Else `AppBarTheme.centerTitle` else **`false`** |
| `titleSpacing` | `double?` | `null` | Else `NavigationToolbar.kMiddleSpacing` |
| `iconTheme` | `IconThemeData?` | `null` | Theme fallback |
| `actionsIconTheme` | `IconThemeData?` | `null` | Theme fallback |
| `systemOverlayStyle` | `SystemUiOverlayStyle?` | `null` | Theme fallback |
| `primary` | `bool` | `true` | `SafeArea(top: primary)` |

Dashboard AppBar call site:

```dart
return PlexAppBar(
  centerTitle: true,
  elevation: 0,
  toolbarHeight: PlexLayout.topbarHeight,
  backgroundColor: PlexThemeData.of(context).colors.surfaceCard,
  surfaceTintColor: Colors.transparent,
  shadowColor: Colors.transparent,
  title: /* selected route title or empty */,
  leading: /* menu IconButton if routes non-empty */,
  actions: [ /* user, notifications, MenuAnchor */ ],
);
```

You can use `PlexAppBar` on any `PlexScreen.buildAppBar()` (or any `Scaffold.appBar`).

---

## 9. Example app: real login + dashboard setup

From `example/lib/main.dart` (abbreviated; constructors match source):

```dart
runApp(PlexApp(
  appInfo: PlexAppInfo(
    title: "Plex Example",
    appLogo: Image.asset("assets/app.png"),
    appLogoDark: Image.asset("assets/app.png"),
    initialRoute: Routes.home,
    versionCode: 1,
    versionName: "v1.0.0",
  ),
  useAuthorization: true,
  loginConfig: PlexLoginConfig(
    layout: PlexLoginLayout.split,
    useBackground: false,
    brandHeadline: "Plex Example",
    brandSubtitle: "Enterprise UI kit for Flutter",
    formTitle: "Sign in",
    formHint: "Use User / Password. Debug builds also accept DebugUser.",
    debugUsername: 'DebugUser',
    debugPassword: 'DebugPassword',
    username: "User",
    password: "Password",
    passwordMaxLength: 15,
    onLogin: (context, email, password) async {
      return AppUser.init(userName: "Abdur Rahman", email: "ar@mail.com");
    },
    userFromJson: (userData) {
      return AppUser.fromJson(userData);
    },
  ),
  dashboardConfig: PlexDashboardConfig(
    useBackground: false,
    disableExpandNavigationRail: false,
    disableNavigationRail: false,
    disableBottomNavigation: false,
    showThemeSwitch: true,
    showBrightnessSwitch: true,
    enableNotifications: true,
    showAnimationSwitch: true,
    hideNavigationRailVersionInfo: false,
    hideNavigationRailLogo: false,
    hideNavigationRailLogoHeight: 100,
    hideNavigationRailLogoWidth: 200,
    dashboardScreens: [
      PlexRoute(
        route: Routes.home,
        category: "Overview",
        title: "Home",
        shortTitle: "Home",
        logo: const Icon(Icons.home_outlined),
        selectedLogo: const Icon(Icons.home),
        screen: (context, {data}) => const HomeOverviewScreen(),
      ),
      // … more PlexRoute entries …
    ],
  ),
  pages: [],
));
```

Credentials in that sample: release pre-fill `User` / `Password`; debug also `DebugUser` / `DebugPassword`. `onLogin` in the example does not validate those strings; it always returns `AppUser.init(...)`.

`pages: []` is valid because `dashboardConfig` is set. Dashboard items are **not** duplicated in `pages`.

In-dashboard navigation from a pane:

```dart
PlexApp.app.dashboardConfig?.navigateOnDashboard(
  PlexApp.app.dashboardConfig!.indexOfRoute(Routes.home),
);
```

Or use `exampleNavigate` in `example/lib/screens/example_chrome.dart`.

---

## 10. Related `PlexApp` APIs for the dashboard

| API | Role |
| --- | --- |
| `PlexApp.app.getUser()` | Current `PlexUser?` |
| `PlexApp.app.updateUser(PlexUser)` | Re-save JSON if a session exists |
| `PlexApp.app.logout()` | Clear session, go to `/Login` |
| `PlexApp.app.showDashboardLoading()` / `hideDashboardLoading()` / `isDashboardLoading()` | Overlay on the dashboard `PlexState` |
| `PlexApp.app.updateDashboardUIAlert(Widget?)` | Banner above the selected pane |
| `PlexApp.app.setNotifications` / `getNotifications` | Used when `enableNotifications` is true |
| `PlexApp.app.getLogo(context)` | Light/dark logo from `PlexAppInfo` |
| `PlexApp.app.showAboutDialogue(context)` | About dialog from the overflow Version item |
| `PlexApp.customDrawerHeader` | Replace drawer header |
| `PlexApp.generateDrawerNavigationButton` | Replace each drawer destination widget |

---

## 11. Checklist to add login + dashboard to an app

1. Implement `PlexUser` (`toJson`, identity getters; optional `getInitialPath`, `getPictureUrl`, `getLoggedInRules`).
2. Set `PlexAppInfo.initialRoute` to a string that exists on `dashboardScreens` (example: `Routes.home` = `"/home"`).
3. Set `useAuthorization: true` and a full `PlexLoginConfig` (`onLogin`, `userFromJson`). Keep `layout: PlexLoginLayout.split` unless you want `PlexLoginLayout.centered`.
4. Set `PlexDashboardConfig(dashboardScreens: [...])` with at least one `PlexRoute` whose `route` equals `initialRoute` (or the user’s `getInitialPath()`).
5. Put pane widgets in `PlexRoute.screen`. Nested `PlexScreen`s should use `useScaffold: false` (see `example/lib/screens/home_screen.dart` and `second_screen.dart`). A `StatelessWidget` is also valid (`home_overview_screen.dart`).
6. Use `external: true` only for screens that should push on the navigator stack.
7. Do not expect a dashboard search box — it is not a `PlexDashboardConfig` field. Put custom widgets in `navigationRailTopWidgets` or `appbarActions` if you need extra chrome.
