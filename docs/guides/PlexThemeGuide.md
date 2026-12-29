# Plex theme

`PlexTheme` builds light and dark Material 3 `ThemeData`, persists brightness / preset / seed / density, and attaches `PlexThemeData` so widgets can read `PlexColorTokens`.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
```

`plex_theme.dart` exports `PlexBrandConfig`, `PlexColorTokens`, `PlexThemeData`, and `PlexThemePreset`.

## Startup

```dart
PlexApp(
  themeFromColor: PlexThemePresets.plex.seed,
  initialThemePresetId: PlexThemePresets.plex.id,
  brandConfig: const PlexBrandConfig(
    fontFamily: 'Roboto',
    density: PlexDensity.comfortable,
  ),
  ...
)
```

Built-in presets: `plex`, `cyan`, `indigo`, `emerald`, `amber`, `rose`, `slate`, `contrast`. Pass a custom list through `PlexApp.themePresets`.

`initialThemePresetId` applies only when no preset is persisted yet.

## Runtime switching

```dart
await PlexTheme.setThemePreset('emerald');
await PlexTheme.setSeedColor(const Color(0xFF0F766E));
PlexTheme.applyBrightnessMode(ThemeMode.dark);
await PlexTheme.setDensity(PlexDensity.compact);
```

`setThemePreset` clears a custom seed. `setSeedColor` stores `PlexThemePresets.customId`.

Read current values with `getThemePresetId()`, `getActivePreset()`, `getActiveSeed()`, `getBrightnessMode()`, and `getDensity()`. Generated themes always set `useMaterial3: true`.

Dashboard menus call the same APIs when `showThemePresetSwitch` and `showDensitySwitch` are true.

## Tokens in widgets

```dart
final PlexThemeData theme = PlexThemeData.of(context);
final PlexColorTokens colors = theme.colors;

ColoredBox(
  color: colors.surfacePage,
  child: Text('Hello', style: TextStyle(color: colors.textPrimary)),
)
```

`PlexTheme.getThemeByBrightness` attaches `PlexThemeData`. A custom `PlexTheme.appTheme` also receives that extension.

Resolution order for brand colors: widget → active preset → `PlexApp.brandConfig` → seed / `ColorScheme`.

## Persistence keys

| Key | Meaning |
| --- | --- |
| `UseBrightnessMode` | `0` system, `1` light, `2` dark |
| `UseThemePreset` | Preset id or `custom` |
| `UseThemeSeed` | Custom seed as ARGB32 |
| `UseDensity` | `0` comfortable, `1` compact |

## Custom `ThemeData`

Set `PlexTheme.appTheme` before or during startup to replace the generated theme. Plex still applies Material 3, visual density, and the `PlexThemeData` extension.

`PlexTheme.appTextTheme` overrides the text theme. Dark mode keeps the same faces and applies light body/display colors.

## Image seed

`PlexApp.themeFromImage` builds light and dark schemes from an image. A persisted preset or custom seed disables the image scheme.

## Example app

Gallery: **Foundations → Theme Studio** (`/themes`), **Color tokens** (`/tokens`), **Typography** (`/typography`).

## Gotchas

- Use `applyBrightnessMode` when the running `PlexApp` must rebuild. Persist-only setters do not refresh `MaterialApp` by themselves.
- Plex supports Material 3 only. A leftover `UseMaterial3` preference is ignored.
- `themeFromColor` and `themeFromImage` cannot both be set unless `PlexTheme.appTheme` is already assigned.
- Apps on 1.0.6+ should import `package:material_ui/material_ui.dart`.
