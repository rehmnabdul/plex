# Plex loading

Spinners, shimmer placeholders, and the `PlexScreen` loading overlay.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_screens/plex_screen.dart';
import 'package:plex/plex_widgets/loading/plex_loader_v1.dart';
import 'package:plex/plex_widgets/loading/plex_loader_v2.dart';
import 'package:plex/plex_widgets/plex_shimmer.dart';
```

## `PlexLoaderV1`

Three-arc spinner. Optional `color1`, `color2`, `color3`.

```dart
const PlexLoaderV1()
```

## `PlexLoaderV2`

Lottie loader used by default on `PlexScreen`.

```dart
const PlexLoaderV2()
```

## `PlexShimmer`

```dart
PlexShimmer(
  child: Container(width: 200, height: 20, color: Colors.white),
)
```

`direction` defaults to left-to-right. Provide a solid child; the shimmer paints over it.

## Screen overlay

```dart
class OrdersState extends PlexState<OrdersScreen> {
  Future<void> reload() async {
    showLoading();
    await fetchOrders();
    hideLoading();
  }

  @override
  PlexLoadingEnum loadingType() => PlexLoadingEnum.version2;
}
```

Dashboard overlay: `PlexApp.app.showDashboardLoading()` / `hideDashboardLoading()`.

## Example app

Gallery: **Loading → PlexLoaderV1** (`/loading/v1`), **PlexLoaderV2** (`/loading/v2`), **PlexShimmer** (`/loading/shimmer`), **PlexScreen loading** (`/loading/screen`).

## Gotchas

- `PlexLoaderV2` needs the packaged Lottie asset from `plex`.
- Call `hideLoading()` in a `finally` block so a failed request cannot leave the overlay up.
