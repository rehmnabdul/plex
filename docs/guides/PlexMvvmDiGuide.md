# Plex MVVM and dependency injection

Plex screens can pair a `PlexScreen` with a `PlexViewModel`. Services register through the tag-based injector.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_di/plex_dependency_injection.dart';
import 'package:plex/plex_screens/plex_screen.dart';
import 'package:plex/plex_view_model/plex_view_model.dart';
```

## Screen

```dart
class HomeScreen extends PlexScreen {
  const HomeScreen({super.key});

  @override
  PlexState<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends PlexState<HomeScreen> {
  @override
  Widget buildBody() {
    return const Center(child: Text('Home'));
  }
}
```

`PlexState` supplies loading overlays, screen-size flags, and `buildBody()`. Override `loadingType()` to choose `PlexLoaderV1` or `PlexLoaderV2`.

## View model

```dart
class HomeScreenViewModel extends PlexViewModel<HomeScreen, HomeScreenState> {
  Future<void> fetchData() async {
    showLoading();
    // load data
    hideLoading();
  }
}
```

Bind the view model from the screen state (`setState` on the view model with the screen state) before calling loading helpers.

Prefer `context.showMessage()` over the deprecated `toast()` helpers.

## Dependency injection

Register before `runApp`:

```dart
injectSingleton<ApiClient>(ApiClient());
injectSingleton<String>('Plex Gallery DI ready', tag: 'gallery');
injectFactory<Logger>((parm) => Logger());
injectSingletonLazy<Cache>((parm) => Cache());
```

Resolve:

```dart
final api = fromPlex<ApiClient>();
final ready = fromPlex<String>(tag: 'gallery');
```

The same type can be registered more than once only when each registration has a distinct `tag`. Lookup without a tag ignores tagged instances.

## Example app

Gallery: **Shell → Dependency injection** (`/shell/di`). `example/lib/main.dart` calls `registerGalleryDependencies()`.

## Gotchas

- `fromPlex` throws if nothing is registered for that type and tag.
- Duplicate untagged registration of the same type throws.
- View-model `state` is null when the screen is not mounted.
