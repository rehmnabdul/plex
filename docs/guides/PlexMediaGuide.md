# Plex media

Network images, the Gantt chart, and the barcode / QR scanner.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_charts/plex_chart_gant.dart';
import 'package:plex/plex_scanner.dart';
import 'package:plex/plex_widgets/plex_network_image.dart';
```

## `PlexNetworkImage`

```dart
PlexNetworkImage(
  imageUrl: 'https://example.com/photo.jpg',
  errorWidget: (context, url, error) => const Icon(Icons.broken_image),
)
```

IO platforms cache through `cached_network_image`. Web uses `Image.network`.

## `PlexChartGant`

```dart
PlexChartGant(
  tasks: [
    GantTask(
      id: '1',
      title: 'Design',
      start: DateTime(2026, 6, 1, 9),
      end: DateTime(2026, 6, 1, 12),
      color: Colors.blue,
    ),
  ],
  chartStart: DateTime(2026, 6, 1, 8),
  chartEnd: DateTime(2026, 6, 1, 18),
)
```

`GantTask` requires `start` before `end`. Defaults: `pixelsPerHour` 60, `rowHeight` 48, `barHeight` 32.

## `PlexScanner`

```dart
final code = await Navigator.of(context).push<String>(
  MaterialPageRoute(builder: (_) => const PlexScanner()),
);
```

The scanner pops the first decoded value. Camera permission is required. Web is supported; torch is hidden on web.

Form autocomplete can set `showBarCode: true` to open the same scanner.

## Example app

Gallery: **Media → PlexNetworkImage** (`/media/network-image`), **PlexChartGant** (`/media/gantt`), **PlexScanner** (`/media/scanner`).

## Gotchas

- Desktop browsers need a camera and HTTPS or localhost.
- Do not assume disk cache on web.
