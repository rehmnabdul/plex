# Plex theme and brand

This guide covers how plex 2.0.1-beta.14 builds Material 3 `ThemeData`, how to read `PlexThemeData` from context, which `PlexBrandConfig` / `PlexDensity` fields exist, the real `PlexColorTokens` names, and how dark mode is switched. Everything below is taken from `lib/plex_theme.dart` and related files at HEAD. Theme is always Material 3; `forceMaterial3` and `PlexTheme.setMaterial3` are deprecated no-ops. Interloop Design is **not** in the pub package — it is a git-only design baseline. The published seed is generic Material Blue Grey 500 (`plexDefaultSeedColor` / `#607D8B`).

## Source links

| Type | Repo path | GitHub |
| --- | --- | --- |
| `PlexTheme` | `lib/plex_theme.dart` | [blob](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_theme.dart) |
| `PlexThemeData` | `lib/plex_theme/plex_theme_data.dart` | [blob](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_theme/plex_theme_data.dart) |
| `PlexBrandConfig`, `PlexDensity` | `lib/plex_theme/plex_brand_config.dart` | [blob](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_theme/plex_brand_config.dart) |
| `PlexColorTokens`, `PlexColorRamp`, `plexDefaultSeedColor` | `lib/plex_theme/plex_color_tokens.dart` | [blob](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_theme/plex_color_tokens.dart) |
| `PlexDim`, `PlexFontSize`, `PlexRadius`, `PlexElevation`, `PlexMotion`, `PlexLayout`, `PlexZIndex` | `lib/plex_utils/plex_dimensions.dart` | [blob](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_utils/plex_dimensions.dart) |
| `PlexApp` / `_PlexAppState` brightness | `lib/plex_package.dart` | [blob](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_package.dart) |
| Dashboard brightness UI | `lib/plex_screens/plex_dashboard_screen.dart` | [blob](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_screens/plex_dashboard_screen.dart) |
| Example theme screen | `example/lib/screens/ui_kit_theme_screen.dart` | [blob](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/screens/ui_kit_theme_screen.dart) |

Imports used by the example:

```dart
import 'package:plex/plex_package.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
```

`package:plex/plex_theme.dart` re-exports `PlexBrandConfig`, `PlexColorTokens`, and `PlexThemeData`. `PlexDensity` comes along with `PlexBrandConfig`.

## 1. `PlexThemeData` (ThemeExtension)

`PlexThemeData` is a `ThemeExtension<PlexThemeData>` attached by `PlexTheme.getThemeByBrightness`. It is named to mirror Flutter’s `ThemeData` and to avoid colliding with the `PlexTheme` facade class.

Constructor:

```dart
const PlexThemeData({
  required this.colors,
  this.fontFamily = 'Roboto',
  this.density = PlexDensity.comfortable,
});
```

Fields:

| Field | Type | Default |
| --- | --- | --- |
| `colors` | `PlexColorTokens` | required |
| `fontFamily` | `String` | `'Roboto'` |
| `density` | `PlexDensity` | `PlexDensity.comfortable` |

### Lookup

```dart
final plex = PlexThemeData.of(context);
final colors = plex.colors;
final density = plex.density;
final font = plex.fontFamily;
```

`of` never returns null. If the extension is missing, it uses `PlexThemeData.fallback(brightness: Theme.of(context).brightness)`, which calls `PlexColorTokens.fallback`.

```dart
static PlexThemeData of(BuildContext context) {
  return Theme.of(context).extension<PlexThemeData>() ??
      PlexThemeData.fallback(brightness: Theme.of(context).brightness);
}
```

`visualDensity` getter: `PlexDensity.compact` → `VisualDensity.compact`; **anything else** (including `comfortable`) → `VisualDensity.standard`. It does **not** use `VisualDensity.comfortable`.

`PlexThemeData.resolve` builds tokens from seed / scheme / brand. If `existing` is passed, `existing.colors` wins as a whole. Font: `existing?.fontFamily ?? brand?.fontFamily ?? 'Roboto'`. Density: `existing?.density ?? brand?.density ?? PlexDensity.comfortable`.

Also: `copyWith`, `lerp` (font and density snap at `t < 0.5`).

## 2. `PlexBrandConfig` and `PlexDensity`

`PlexDensity` has **exactly two** values:

```dart
enum PlexDensity {
  comfortable,
  compact,
}
```

`PlexBrandConfig` is optional on `PlexApp`. All fields are optional. Logos are **not** here — they stay on `PlexAppInfo.appLogo` / `appLogoDark`.

```dart
const PlexBrandConfig({
  this.brandPrimary,
  this.brandInk,
  this.success,
  this.warning,
  this.danger,
  this.info,
  this.fontFamily,
  this.density,
});
```

| Field | Type | Used as |
| --- | --- | --- |
| `brandPrimary` | `Color?` | Seed when resolving tokens; also `scheme.primary` override |
| `brandInk` | `Color?` | Neutral / ink anchor (`textPrimary` in light) |
| `success` | `Color?` | Status success (else `PlexColorTokens.fallbackSuccess`) |
| `warning` | `Color?` | Status warning (else `fallbackWarning`) |
| `danger` | `Color?` | Status danger (else `scheme.error`) |
| `info` | `Color?` | Status info (else primary) |
| `fontFamily` | `String?` | Theme font; package default is Roboto when null. `PlexTheme.appTextTheme` still wins over this when set. |
| `density` | `PlexDensity?` | Compact vs comfortable (see `visualDensity` above) |

Color resolution order (from the class doc and `PlexColorTokens.resolve`): widget-level `widgetColors` → `PlexBrandConfig` → `ColorScheme` / seed → generic fallbacks.

If `widgetColors` is non-null, `resolve` returns it immediately and ignores brand/seed.

```dart
runApp(PlexApp(
  themeFromColor: PlexTheme.defaultSeedColor,
  brandConfig: const PlexBrandConfig(
    brandPrimary: Color(0xFF1565C0),
    brandInk: Color(0xFF3E4C5A),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFED6C02),
    danger: Color(0xFFD32F2F),
    info: Color(0xFF1565C0),
    fontFamily: 'Roboto',
    density: PlexDensity.comfortable,
  ),
  appInfo: appInfo,
  pages: pages,
));
```

The example app only sets density:

```dart
brandConfig: const PlexBrandConfig(
  density: PlexDensity.comfortable,
),
```

`PlexTheme._maybeBrandConfig()` reads `PlexApp.app.brandConfig` inside try/catch; if `PlexApp.app` is not assigned yet, brand is treated as null.

## 3. Seeds, `PlexTheme`, and generated `ThemeData`

Package seed:

```dart
const Color plexDefaultSeedColor = Color(0xFF607D8B); // Material Blue Grey 500
```

`PlexTheme.defaultSeedColor` is that same constant. `PlexTheme.defaultFontFamily` is `'Roboto'`.

`PlexApp.themeFromColor` defaults to `PlexTheme.defaultSeedColor`. You cannot combine a **custom** `themeFromColor` with `themeFromImage` unless `PlexTheme.appTheme` is already set (constructor throws `"Use either \"themeFromColor\" or \"themeFromImage\""`).

`GetMaterialApp` (after init) uses:

```dart
theme: PlexTheme.getThemeByBrightness(Brightness.light),
darkTheme: PlexTheme.getThemeByBrightness(Brightness.dark),
themeMode: themeMode,
```

`getThemeByBrightness` always sets `useMaterial3: true`. It stores the built `PlexThemeData` in an internal map keyed by brightness. Context-free static color getters (`selectionColor`, `navigationTagColor`, `navigationTagTextColor`, `inputErrorColor`, `inputBackgroundColor`) prefer the **light** stored extension so building dark last does not leak dark surfaces.

If `PlexTheme.appTheme` is non-null, that `ThemeData` is used as the base and a `PlexThemeData` extension is merged onto it.

Image schemes: `_imageColorScheme` returns `PlexApp.app.imageColorScheme` only for **light** brightness when `themeFromImage != null`. Dark brightness always uses the seed (`themeFromColor`).

`PlexTheme.appTextTheme`: when set, it becomes the `textTheme`. In dark mode it is `apply`’d with white `bodyColor` / `displayColor`. It wins over `PlexBrandConfig.fontFamily` for the text theme, but the extension’s `fontFamily` still comes from brand / default.

Other `PlexTheme` APIs:

| API | Behavior |
| --- | --- |
| `isMaterial3()` | Always `true`. Prefs key `UseMaterial3` is ignored. |
| `setMaterial3(bool)` | Deprecated no-op. |
| `isDarkMode(BuildContext)` | See dark mode section. |
| `getBrightnessMode()` / `setBrightnessMode(ThemeMode)` | Prefs key `"UseBrightnessMode"`. |
| `getActiveTheme(context)` | `getThemeByBrightness` for current dark/light. |
| `getTextTheme(context)` | That theme’s `textTheme`. |
| `randomColor()` | Random `ColorScheme.fromSeed` primary. |

## 4. Color tokens and ramps

Do not invent names. These are the fields on `PlexColorTokens`.

### `PlexColorRamp` (11 stops)

`shade50`, `shade100`, `shade200`, `shade300`, `shade400`, `shade500`, `shade600`, `shade700`, `shade800`, `shade900`, `shade950`.

Factory: `PlexColorRamp.fromAnchor(Color anchor, {double anchorStop = 0.5})` tints toward white and shades toward black. Also `lerp`.

`PlexColorTokens` holds two ramps: `neutral` and `brand`.

### Surfaces

`surfacePage`, `surfaceCard`, `surfaceSunken`, `surfaceHover`, `surfaceInverse`, `surfaceBrand`

Light fallbacks used when brightness is light: page `#F5F7FA`, card `#FFFFFF`, sunken `#E8ECF1`. Dark package constants: `plexDarkSurfacePage` `#181D25`, `plexDarkSurfaceCard` `#20262F`, `plexDarkSurfaceSunken` `#2A323F`. Light ink fallback `#3E4C5A`. Dark primary text `plexDarkTextPrimary` `#EEF0F4`.

### Text

`textPrimary`, `textSecondary`, `textMuted`, `textDisabled`, `textInverse`, `textLink`, `textBrand`

### Brand

`brandPrimary`, `brandPrimaryHover`, `brandPrimaryActive`, `brandInk`, `brandInkHover`

### Borders and ring

`borderSubtle`, `borderDefault`, `borderStrong`, `borderFocus`, `ring`, `selection`

### Status (each has base, soft, ink)

`statusSuccess`, `statusSuccessSoft`, `statusSuccessInk`  
`statusInfo`, `statusInfoSoft`, `statusInfoInk`  
`statusWarning`, `statusWarningSoft`, `statusWarningInk`  
`statusDanger`, `statusDangerSoft`, `statusDangerInk`

Static status fallbacks on `PlexColorTokens`:

| Constant | Value |
| --- | --- |
| `fallbackSuccess` | `#2E7D32` |
| `fallbackSuccessSoft` | `#E8F5E9` |
| `fallbackSuccessInk` | `#1B5E20` |
| `fallbackWarning` | `#ED6C02` |
| `fallbackWarningSoft` | `#FFF3E0` |
| `fallbackWarningInk` | `#E65100` |
| `fallbackDanger` | `#D32F2F` |
| `fallbackDangerSoft` | `#FFEBEE` |
| `fallbackDangerInk` | `#B71C1C` |

`info` with no brand override uses **primary**, not a separate fallback color.

```dart
final colors = PlexThemeData.of(context).colors;

Container(color: colors.surfacePage);
Text('Hello', style: TextStyle(color: colors.textPrimary));
FilledButton(
  onPressed: () {},
  child: Text('Save', style: TextStyle(color: colors.textInverse)),
);
```

`PlexTheme` statics mapped from tokens (with hex fallbacks if no extension is stored yet):

| Getter | Token | Fallback |
| --- | --- | --- |
| `selectionColor` | `colors.selection` | `#ACCEF7` |
| `navigationTagColor` | `colors.statusSuccess` | `Colors.lightGreen` |
| `navigationTagTextColor` | `colors.statusSuccessInk` | `Colors.black` |
| `inputErrorColor` | `colors.statusDanger` | `#ba1a1a` |
| `inputBackgroundColor` | `colors.surfaceSunken` | `#E8ECF1` |

Generated component themes (from `getThemeByBrightness`) wire buttons, inputs, cards, dialogs, and sheets to these tokens (`brandPrimary`, `textInverse`, `borderDefault`, `borderFocus`, `statusDanger`, `surfaceCard`, `surfacePage`, `surfaceSunken`, `PlexRadius.md` / `lg` / `xl`, `PlexElevation.sm` / `lg`, `PlexLayout.topbarHeight`).

## 5. Dark mode — how Plex actually switches brightness

There is **no** public `PlexApp.setDarkMode`. Brightness is a `ThemeMode` on `_PlexAppState`, persisted through `PlexTheme`, and applied as `GetMaterialApp.themeMode`.

### Persistence (`PlexTheme`)

Prefs key: `"UseBrightnessMode"` (int).

| Stored int | `ThemeMode` |
| --- | --- |
| `0` (or missing) | `ThemeMode.system` |
| `1` | `ThemeMode.light` |
| `2` | `ThemeMode.dark` |

```dart
PlexTheme.getBrightnessMode(); // ThemeMode
PlexTheme.setBrightnessMode(ThemeMode.dark);
```

`setBrightnessMode` only writes prefs. It does **not** call `setState` on `PlexApp`. The running `GetMaterialApp.themeMode` will not change until `_PlexAppState.handleBrightnessChange` runs.

### `isDarkMode(context)`

1. Read `getBrightnessMode()`.
2. If that is `ThemeMode.system`, treat platform brightness from `MediaQuery.of(context).platformBrightness` as light or dark.
3. Return whether the resolved mode is `ThemeMode.dark`.

Used by `PlexApp.getLogo` and `getActiveTheme`.

### App state (`_PlexAppState` in `lib/plex_package.dart`)

On init, after prefs:

```dart
themeMode = PlexTheme.isDarkMode(context) ? ThemeMode.dark : ThemeMode.light;
```

So the **first** `GetMaterialApp` frame is always explicit light or dark, even if prefs say `system`. `handleBrightnessChange` then stores the user’s pick:

```dart
void handleBrightnessChange(ThemeMode themeMode) {
  setState(() {
    this.themeMode = themeMode;
    PlexTheme.setBrightnessMode(themeMode);
  });
}
```

That callback is passed into `PlexDashboardScreen`.

### Dashboard UI

Brightness controls appear only when **both** are true:

- `PlexDashboardConfig.showThemeSwitch` (default `true`)
- `PlexDashboardConfig.showBrightnessSwitch` (default `true`)

The submenu offers System, Dark, and Light, each calling `handleBrightnessChange(ThemeMode.system | dark | light)`.

`showMaterialSwitch` is deprecated and ignored (Material 3 is always on). `_PlexAppState.handleMaterialVersionChange` still toggles a local `useMaterial3` flag and calls `PlexTheme.setMaterial3`, which is a no-op.

### Reading brightness in widgets

```dart
final dark = PlexTheme.isDarkMode(context);
final mode = PlexTheme.getBrightnessMode();
final brightness = Theme.of(context).brightness;
```

The example theme screen uses `Theme.of(context).brightness` for a Dark/Light badge.

## 6. Spacing, type, radius, elevation, motion, layout, z-index

All of these are static const classes with private constructors in `lib/plex_utils/plex_dimensions.dart`. Historic fields keep their original values; extra 4px-grid / type steps were added later.

### `PlexDim`

`zero` 0, `half` 0.5, `mini` 2, `smallest` 4, `small` 8, `smallMedium` 12, `medium` 16, `mediumPlus` 20, `largeMinus` 24, `large` 32, `largePlus` 40, `extraLargeMinus` 48, `extraLarge` 64, `huge` 80, `extraHuge` 96.

Helpers: `space(double)`, `spaceMini()`, `spaceSmallest()`, `spaceSmall()`, `spaceMedium()` — each returns a square `SizedBox`.

### `PlexFontSize`

`smallest` 9, `small` 11.5, `normal` 13.5, `caption` 12, `body` 14, `medium` 15, `bodyLarge` 16, `large` 18, `title` 20, `extraLarge` 24, `displaySmall` 30, `displayMedium` 38, `displayLarge` 48, `displayExtraLarge` 60.

### `PlexRadius`

`xs` 4, `sm` 6, `md` 8, `lg` 12, `xl` 16, `xxl` 24, `pill` 999.

### `PlexElevation`

`xs` 1, `sm` 2, `md` 4, `lg` 8, `xl` 16.

### `PlexMotion`

Durations: `durFast` 120ms, `durNormal` 200ms, `durSlow` 320ms.  
Curves: `easeStandard` `Cubic(0.4, 0, 0.2, 1)`, `easeOut` `Cubic(0.0, 0, 0.2, 1)`, `easeIn` `Cubic(0.4, 0, 1, 1)`.

### `PlexLayout`

| Token | Value | Note |
| --- | --- | --- |
| `sidebarCollapsed` | 76 | Optional token for later phases |
| `sidebarExpanded` | 264 | Optional token for later phases |
| `railCollapsed` | 90 | Current `PlexNavigationRail` collapsed width |
| `railExpanded` | 260 | Current `PlexNavigationRail` expanded width |
| `topbarHeight` | 64 | Used as `AppBarTheme.toolbarHeight` |
| `containerMax` | 1320 | |

Do not swap rail widgets onto `sidebarCollapsed` / `sidebarExpanded` expecting the rail to follow — the rail reads `railCollapsed` / `railExpanded`.

### `PlexZIndex`

`base` 1, `sticky` 100, `sidebar` 200, `topbar` 300, `dropdown` 800, `overlay` 900, `modal` 1000, `toast` 1100.

```dart
Padding(
  padding: const EdgeInsets.all(PlexDim.medium),
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: PlexThemeData.of(context).colors.surfaceCard,
      borderRadius: BorderRadius.circular(PlexRadius.lg),
    ),
    child: Text(
      'Caption',
      style: TextStyle(
        fontSize: PlexFontSize.caption,
        color: PlexThemeData.of(context).colors.textMuted,
      ),
    ),
  ),
);
```

## 7. Copy-paste: read tokens in a screen

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';

class ThemeProbe extends StatelessWidget {
  const ThemeProbe({super.key});

  @override
  Widget build(BuildContext context) {
    final plex = PlexThemeData.of(context);
    final colors = plex.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(PlexDim.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dark ? 'Dark' : 'Light',
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: PlexFontSize.title,
            ),
          ),
          Text(
            plex.fontFamily,
            style: TextStyle(
              color: colors.textMuted,
              fontSize: PlexFontSize.caption,
            ),
          ),
          Text('Density: ${plex.density.name}'),
          const SizedBox(height: PlexDim.small),
          Wrap(
            spacing: PlexDim.small,
            children: [
              _box('surfacePage', colors.surfacePage, colors),
              _box('surfaceCard', colors.surfaceCard, colors),
              _box('brandPrimary', colors.brandPrimary, colors),
              _box('statusSuccess', colors.statusSuccess, colors),
              _box('statusWarning', colors.statusWarning, colors),
              _box('statusDanger', colors.statusDanger, colors),
            ],
          ),
        ],
      ),
    );
  }

  Widget _box(String label, Color color, PlexColorTokens colors) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(PlexRadius.md),
            border: Border.all(color: colors.borderSubtle),
          ),
        ),
        Text(label, style: TextStyle(fontSize: PlexFontSize.caption)),
      ],
    );
  }
}
```

## Example app

Live swatches: [`example/lib/screens/ui_kit_theme_screen.dart`](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/screens/ui_kit_theme_screen.dart).

Registered in `example/lib/main.dart` as route `Routes.uiTheme` (`"/ui-theme"`), title `"Theme & brand"`. It calls `PlexThemeData.of(context)`, shows seed `#607D8B`, `plex.density.name`, `plex.fontFamily`, and swatches for `surfacePage`, `surfaceCard`, `surfaceSunken`, `surfaceHover`, `brandPrimary`, `brandInk`, `statusSuccess`, `statusInfo`, `statusWarning`, `statusDanger`.

Bootstrap in `example/lib/main.dart` uses `themeFromColor: PlexTheme.defaultSeedColor` and `PlexBrandConfig(density: PlexDensity.comfortable)` only — brand color fields stay null so seed fallbacks apply. Dashboard `showThemeSwitch` / `showBrightnessSwitch` are both `true`.

## Notes / gotchas

- **Material 3 is unconditional.** `useMaterial3: true` in generated `ThemeData`. `forceMaterial3`, `setMaterial3`, and `showMaterialSwitch` do not restore Material 2.
- **`PlexDensity.comfortable` ≠ `VisualDensity.comfortable`.** The extension maps comfortable → `VisualDensity.standard`.
- **`PlexTheme.appTextTheme` overrides brand font for `textTheme`**, but `PlexThemeData.fontFamily` still comes from `PlexBrandConfig.fontFamily` or `'Roboto'`.
- **Image color scheme is light-only.** Dark `ThemeData` uses `themeFromColor`.
- **Custom seed + image throws** at `PlexApp` construction when `appTheme` is null.
- **`setBrightnessMode` alone will not rebuild the app.** Dashboard `handleBrightnessChange` both writes prefs and `setState`s `themeMode`.
- **First frame after init is never `ThemeMode.system`.** Init resolves system to light or dark via `isDarkMode(context)`.
- **Brightness menu needs both flags.** `showThemeSwitch && showBrightnessSwitch`.
- **No `PlexApp` API to set theme mode** from your own code except going through the dashboard callback (or rebuilding with a new `themeMode` you do not control). You can still *read* via `PlexTheme.isDarkMode` / `getBrightnessMode`.
- **Token names are the fields listed above.** There is no `primaryContainer`, `onSurface`, Interloop palette, or other undocumented token in `PlexColorTokens`.
- **Interloop Design is not shipped on pub.dev.** Override with `themeFromColor` and `PlexBrandConfig`; do not expect a third-party brand kit inside `plex: 2.0.1-beta.14`.
