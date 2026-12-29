# Plex state

`PlexWidget` rebuilds from a controller. `PlexRx` is a small observable for local values.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_rx/plex_rx.dart';
import 'package:plex/plex_widget.dart';
```

## `PlexWidget`

```dart
final controller = PlexWidgetController<int>(data: 0);

PlexWidget<int>(
  controller: controller,
  createWidget: (context, data) => Text('Count: $data'),
);

controller.setValue((controller.data ?? 0) + 1);
```

`setValue` notifies listeners. Optional `onUpdate(previous, updated)` runs on change. `PlexWidget` disposes its controller when the widget is disposed, so do not share one controller across unrelated trees unless you manage lifetime yourself.

Form fields use `PlexWidgetController` for selection and error text.

## `PlexRx`

```dart
final count = 0.plexObs;

Text('Count: ${count.value}').plexRxWidget(count);

count.value = 1;
```

Assigning `value` notifies `PlexRxWidget` listeners.

## Example app

Gallery: **State → PlexWidget** (`/state/plex-widget`) and **PlexRx** (`/state/plex-rx`).

## Gotchas

- `PlexWidget.createWidget` receives `dynamic data`. Cast when you need the typed value.
- Do not call `setValue` after the owning `PlexWidget` has disposed the controller.
