# Plex buttons

Plex form actions use `PlexFormFieldButton`. Toolbars and table rows use `PlexIconButton`.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex/plex_widgets/plex_icon_button.dart';
```

## `PlexFormFieldButton`

```dart
PlexFormFieldButton(
  properties: const PlexFormFieldGeneric(title: 'Save'),
  buttonType: PlexButtonType.filled,
  buttonIcon: const Icon(Icons.save),
  buttonClick: () {},
)
```

| Param | Default | Notes |
| --- | --- | --- |
| `properties` | empty generic | `title`, `enabled`, `helperText`, margin |
| `buttonType` | `elevated` | `elevated`, `text`, `outlined`, `filled`, `filledTonal` |
| `buttonIcon` | `null` | Icon-only when title is null |
| `buttonClick` | `null` | Disabled when `properties.enabled` is false |
| `buttonStyle` | `null` | Optional Material `ButtonStyle` |

`PlexButtonSize` (`sm` / `md` / `lg`) is used by `PlexIconButton`.

## `PlexIconButton`

```dart
PlexIconButton(
  icon: const Icon(Icons.refresh),
  label: 'Refresh',
  variant: PlexIconButtonVariant.outline,
  size: PlexButtonSize.md,
  onPressed: reload,
)
```

| Param | Default |
| --- | --- |
| `variant` | `ghost` (`ghost`, `solid`, `outline`) |
| `size` | `md` |
| `enabled` | `true` |
| `label` | tooltip / semantics |

## Example app

Gallery: **Buttons → PlexFormFieldButton** (`/buttons/form-field`) and **PlexIconButton** (`/buttons/icon`).

## Gotchas

- Prefer `filledTonal`, not a `tonal` enum value. `PlexButtonType` has no `tonal` member.
- Put buttons in a bounded row or wrap. Default form-field margin is horizontal 16 / vertical 8.
