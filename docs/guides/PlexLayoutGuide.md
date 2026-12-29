# Plex layout

Cards, glass surfaces, the neo-glass background, and spacing tokens.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widgets/plex_backgrounds/plex_background.dart';
import 'package:plex/plex_widgets/plex_card.dart';
import 'package:plex/plex_widgets/plex_card_glass.dart';
```

## `PlexCard`

```dart
PlexCard(
  onTap: () {},
  child: const Text('Standard card'),
)
```

Defaults: elevation `PlexDim.medium`, corner radius `PlexDim.small`. Use `disableDefaultPadding` or `padding` to control inner spacing. `onLongPressed` is optional.

## `PlexCardGlassEffect`

```dart
PlexCardGlassEffect(
  child: Padding(
    padding: const EdgeInsets.all(PlexDim.medium),
    child: Text('Glass card'),
  ),
)
```

Login and dashboard can sit on this treatment. Optional `glassColor`, `borderColor`, and dark-mode counterparts.

## `PlexBackground`

```dart
PlexBackground(
  type: PlexBackgroundType.neoGlass,
  child: child,
)
```

`PlexLoginConfig.useBackground` and `PlexDashboardConfig.useBackground` enable the same background on the shell.

## Spacing and type tokens

| Token | Examples |
| --- | --- |
| `PlexDim` | `small` 8, `medium` 16, `large` 32, `largeMinus` 24 |
| `PlexFontSize` | `caption`, `body`, `title` |
| `PlexRadius` | `sm` 6, `md` 8, `lg` 12, `pill` |

```dart
spaceSmall();
spaceMedium();
PlexDim.medium;
```

`space*` helpers return a square `SizedBox`.

## Example app

Gallery: **Layout → PlexCard** (`/layout/card`), **PlexCardGlassEffect** (`/layout/glass-card`), **PlexBackground** (`/layout/background`), **Spacing specimens** (`/layout/spacing`).

## Gotchas

- Glass cards expect a non-flat backdrop. Pair them with `PlexBackground` or a dashboard background.
- `PlexCard` applies default padding unless you disable it.
