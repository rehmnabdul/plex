# View models and reactivity

PLEX does **not** ship a Provider/Riverpod-style MVVM stack. The README’s “MVVM” line is informal. What exists:

1. **`PlexWidget` + `PlexWidgetController`** — primary rebuild mechanism (`ChangeNotifier`).
2. **`PlexViewModel` / `PlexViewViewModel`** — optional holders that forward `showLoading` / `hideLoading` to a `PlexState` / `PlexViewState` after you call `setState`.
3. **`PlexRx` / `PlexRxWidget`** — tiny observer with `debugPrint` on every write.
4. **GetX** — used for **routing** (`get: ^4.6.6`) via the `Plex` facade. There is no Plex `GetxController` base class.
5. **Tag DI** — `injectSingleton` / `fromPlex`.

**Interloop Design** is not in the pub package.

## Source

| Type | Repo path | GitHub (`feature/ui-revamp`) |
| --- | --- | --- |
| `PlexWidget`, `PlexWidgetController`, `PlexInputWidgetController` | `lib/plex_widget.dart` | [plex_widget.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widget.dart) |
| `PlexViewModel`, `PlexViewViewModel` | `lib/plex_view_model/plex_view_model.dart` | [plex_view_model.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_view_model/plex_view_model.dart) |
| `PlexRx`, `PlexRxWidget` | `lib/plex_rx/plex_rx.dart` | [plex_rx.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_rx/plex_rx.dart) |
| `Plex` routing | `lib/plex_utils/plex_routing.dart` | [plex_routing.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_utils/plex_routing.dart) |
| DI | `lib/plex_di/plex_dependency_injection.dart` | [plex_dependency_injection.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_di/plex_dependency_injection.dart) |

Example: [`example/lib/screens/second_screen.dart`](../../example/lib/screens/second_screen.dart) · [GitHub](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/screens/second_screen.dart)

## 1. `PlexWidgetController` (use this first)

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_widget.dart';

class CounterPanel extends StatefulWidget {
  const CounterPanel({super.key});

  @override
  State<CounterPanel> createState() => _CounterPanelState();
}

class _CounterPanelState extends State<CounterPanel> {
  final PlexWidgetController<int> controller = PlexWidgetController<int>(data: 0);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PlexWidget<int>(
          controller: controller,
          createWidget: (context, data) => Text('Count: $data'),
        ),
        FilledButton(
          onPressed: () {
            final int next = (controller.data ?? 0) + 1;
            controller.setValue(next);
            // or, for num types: controller.increment();
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
```

`PlexWidgetController` methods:

- `setValue(T? data)` — assigns, `notifyListeners`, then `onUpdate?(previous, updated)`
- `increment({num increment = 1})` / `decrement({num decrement = 1})` — cast `data` as `num`
- `dispose()` — idempotent (`isDisposed`)
- `PlexWidgetController.controller(existing)` — reallocates if the old instance was disposed, keeping `data` and `onUpdate`

`PlexWidget` listens in `initState` and **disposes the controller in `dispose`**. Do not share one controller across two `PlexWidget`s that both dispose it.

`createWidget` is `Widget Function(BuildContext context, dynamic data)`.

`PlexInputWidgetController<T, E>` adds `error` and `setError`.

## 2. Optional `PlexViewModel`

```dart
class MyViewModel extends PlexViewModel<MyPlexScreen, MyPlexScreenState> {}
```

It only stores a `PlexState` pointer:

- `setState(St state)` — you must call this yourself (e.g. in the screen `initState`)
- `state` / `context` — `null` if unset or `!mounted` (prints an error via GetX `printError`)
- `showLoading()` / `hideLoading()` — forwarded to that state. VM `hideLoading()` does not take `force`
- `isLoading()` — calls `state?.isLoading()` but **does not return** the `bool` (the method has no return type). Read loading from the screen/view state instead
- `toast` / `toastDelayed` — **deprecated**; use `context.showMessage`

`PlexViewViewModel<Sc extends PlexView, St extends PlexViewState<Sc>>` is the same for `PlexView` (no toast helpers).

PLEX does **not** auto-bind the view model. The example app keeps controllers on a `PlexViewModel` subclass and never calls `setState` on it — that is valid if you only use it as a bag of controllers.

```dart
import 'package:plex/plex_screens/plex_screen.dart';
import 'package:plex/plex_view_model/plex_view_model.dart';
import 'package:plex/plex_widget.dart';

class UpdatableScreenViewModel
    extends PlexViewModel<UpdatableScreen, _UpdatableScreenState> {
  final PlexWidgetController<int> updateController =
      PlexWidgetController<int>(data: 0);
}

class UpdatableScreen extends PlexScreen {
  const UpdatableScreen({super.key}) : super(useScaffold: false);

  @override
  PlexState<UpdatableScreen> createState() => _UpdatableScreenState();
}

class _UpdatableScreenState extends PlexState<UpdatableScreen> {
  final UpdatableScreenViewModel viewModel = UpdatableScreenViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.setState(this); // only needed for showLoading / context
  }

  @override
  Widget buildBody() {
    return PlexWidget(
      controller: viewModel.updateController,
      createWidget: (context, data) => Text('PlexWidget Counter: $data'),
    );
  }
}
```

## 3. `PlexRx`

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_rx/plex_rx.dart';

final PlexRx counter = 0.plexObs;

class RxLabel extends StatelessWidget {
  const RxLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('Value: ${counter.value}').plexRxWidget(counter);
  }
}
```

- `PlexRx(Object value)` / `object.plexObs`
- Setting `value` notifies listeners **and** `debugPrint`s `"Rx $id-$value"`
- `PlexRxWidget(widget, rx)` rebuilds the **same child instance**; it does not rebuild from `rx.value` automatically unless the child reads `rx.value` during `build`
- `Widget.plexRxWidget(PlexRx rx)` extension

This is a small helper, not a full reactive framework.

## 4. GetX routing (`Plex`)

```dart
import 'package:plex/plex_utils/plex_routing.dart';

Plex.to(SomePage(), arguments: payload);
Plex.toNamed('/home', arguments: payload, parameters: {'id': '1'});
Plex.offAndToNamed('/Login');
Plex.back(result: true);
```

These wrap `Get.to`, `Get.toNamed`, `Get.offAndToNamed`, `Get.back`. Dashboard logout uses `Plex.offAndToNamed(PlexRoutesPaths.loginPath)`.

There is no Plex `Obx` / `GetxController` wrapper.

## 5. Dependency injection

```dart
import 'package:plex/plex_di/plex_dependency_injection.dart';

injectSingleton(MyService());
injectSingletonLazy<MyService>((parm) => MyService());
injectFactory<MyService>((parm) => MyService());

final MyService svc = fromPlex<MyService>();
final MyService tagged = fromPlex<MyService>(tag: 'v2');
```

Re-registering the same type without a new `tag` throws. `fromPlex` throws if nothing is registered.

The example `main.dart` calls `injectSingleton(MyUser(...))` before `runApp`.

## Gotchas

- Prefer `PlexWidgetController` for UI updates. `PlexViewModel` is not a lifecycle-aware store unless you call `setState`.
- `PlexWidget.dispose` disposes its controller.
- Deprecated VM toasts should not be used in new code.
