# Plex feedback

Sheets, dialogs, and toasts for info, errors, and confirmations.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_utils/plex_messages.dart';
import 'package:plex/plex_widgets/plex_info_dialog.dart';
import 'package:plex/plex_widgets/plex_info_sheet.dart';
```

## `PlexInfoSheet`

```dart
await PlexInfoSheet.show(
  context: context,
  title: 'Saved',
  message: 'The order was stored.',
  type: PlexInfoSheetType.info, // error, alert, ...
  showOk: true,
  showCancel: false,
);
```

Custom actions: `actions: [PlexInfoSheetAction(label: 'Retry', onPressed: () async { retry(); return true; })]`. Return `true` to close the sheet.

## `PlexInfoDialog`

```dart
await PlexInfoDialog.show(
  context: context,
  title: 'Delete order?',
  message: 'This cannot be undone.',
  type: PlexInfoDialogType.alert,
  showCancel: true,
  onOk: deleteOrder,
);
```

`customContent` inserts a widget between the message and the actions.

## Toasts

```dart
context.showMessage(
  'Upload complete',
  title: 'Success',
  type: MessageType.success,
  style: MessageStyle.flat,
);
```

`MessageType`: `info`, `success`, `error`, `warning`. `MessageStyle`: `minimal`, `fillColored`, `flatColored`, `flat`, `simple`.

Inside `PlexApp`, the same helper is available on `BuildContext`. Prefer `showMessage` over deprecated screen `toast()` methods.

## Example app

Gallery: **Feedback → PlexInfoSheet** (`/feedback/info-sheet`), **PlexInfoDialog** (`/feedback/info-dialog`), **Toasts** (`/feedback/toasts`).

## Gotchas

- `PlexInfoSheet.show` and `PlexInfoDialog.show` use a named `context:` argument.
- Toast `style` is `MessageStyle`, not a text style.
