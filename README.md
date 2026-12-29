# PLEX: Enterprise-Grade Flutter UI Framework

<table>
  <tr>
    <td align="center" valign="top">
      <img src="https://avatars.githubusercontent.com/u/17247881?v=4" width="120" style="border-radius:50%" alt="Abdur Rahman"/>
      <br/>
      <b>Abdur Rahman</b><br/>
      <a href="https://github.com/rehmnabdul">GitHub</a> |
      <a href="https://www.linkedin.com/in/rehmnabdul/">LinkedIn</a> |
      <a href="https://abdurrahman.pk/">Portfolio</a>
    </td>
  </tr>
</table>

PLEX is an open-source Flutter UI framework for enterprise apps. It provides the application shell, theme presets, form and table widgets, networking, and MVVM helpers so teams can ship consistent business screens quickly.

On Plex 1.0.6 and later, import `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`.

---

## Features

- **Application shell**: `PlexApp` with login, dashboard rail, stacked routes, and notifications
- **Theme presets**: named seeds, custom seed, brightness, and density, persisted at runtime. Themes always use Material 3
- **Widgets**: forms, inputs, buttons, cards, feedback, loaders, media, and navigation
- **Tables**: `PlexDataGrid` for new screens; legacy tables remain available
- **MVVM and DI**: `PlexScreen`, `PlexViewModel`, and tag-based injection
- **Networking and SignalR**: JSON APIs, file and byte downloads, hub client
- **Storage**: `PlexSp` for session and preferences

---

## Screenshots

Gallery captures from the current example app.

| Login | Catalog | Theme Studio |
|:---:|:---:|:---:|
| ![Login](screenshots/gallery/login.png) | ![Catalog](screenshots/gallery/catalog.png) | ![Theme Studio](screenshots/gallery/theme-studio.png) |

| Foundations | Buttons | Inputs | Forms |
|:---:|:---:|:---:|:---:|
| ![Foundations](screenshots/gallery/foundations.png) | ![Buttons](screenshots/gallery/buttons.png) | ![Inputs](screenshots/gallery/inputs.png) | ![Forms](screenshots/gallery/forms.png) |

| Tables | Navigation | Layout | Feedback |
|:---:|:---:|:---:|:---:|
| ![Tables](screenshots/gallery/tables.png) | ![Navigation](screenshots/gallery/navigation.png) | ![Layout](screenshots/gallery/layout.png) | ![Feedback](screenshots/gallery/feedback.png) |

| Loading | Media | State | Shell |
|:---:|:---:|:---:|:---:|
| ![Loading](screenshots/gallery/loading.png) | ![Media](screenshots/gallery/media.png) | ![State](screenshots/gallery/state.png) | ![Shell](screenshots/gallery/shell.png) |

| Legacy |
|:---:|
| ![Legacy](screenshots/gallery/legacy.png) |

---

## Getting started

```yaml
dependencies:
  plex: ^1.0.9
  material_ui: ^1.14.0
```

```sh
flutter pub get
```

Minimal bootstrap. Full setup: [`docs/guides/PlexAppInitializationGuide.md`](docs/guides/PlexAppInitializationGuide.md).

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    PlexApp(
      appInfo: PlexAppInfo(
        title: 'My Enterprise App',
        appLogo: const Icon(Icons.business),
        initialRoute: '/home',
      ),
      initialThemePresetId: PlexThemePresets.plex.id,
      dashboardConfig: PlexDashboardConfig(
        dashboardScreens: [
          PlexRoute(
            route: '/home',
            title: 'Home',
            screen: (context, {dynamic data}) => const HomeScreen(),
          ),
        ],
      ),
    ),
  );
}
```

---

## Initialization and platform guides

| Guide | Use |
| --- | --- |
| [Application initialization](docs/guides/PlexAppInitializationGuide.md) | `PlexApp`, login, dashboard, routes, `PlexUser` |
| [Theme](docs/guides/PlexThemeGuide.md) | Presets, seed, brightness, density, tokens |
| [MVVM and DI](docs/guides/PlexMvvmDiGuide.md) | Screens, view models, `injectSingleton` / `fromPlex` |
| [Networking](docs/guides/PlexNetworkingGuide.md) | `PlexCalls`, `PlexNetworking`, downloads |
| [SignalR](docs/guides/PlexSignalRGuide.md) | Hub config, start, invoke |

---

## Widget catalog

| Widget | How to use | Guide |
| --- | --- | --- |
| `PlexFormFieldButton` | Labeled or icon form action with `buttonType` and `buttonClick` | [Buttons](docs/guides/PlexButtonsGuide.md) |
| `PlexIconButton` | Toolbar icon button with `ghost`, `solid`, or `outline` | [Buttons](docs/guides/PlexButtonsGuide.md) |
| `PlexFormFieldInput` | Text or password field with `PlexFormFieldGeneric` chrome | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |
| `PlexFormFieldDate` | Date, time, or date-time picker field | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |
| `PlexFormFieldDropdown` | Single-select field from a list or async items | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |
| `PlexFormFieldMultiSelect` | Multi-select field from a list or async items | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |
| `PlexFormFieldAutoComplete` | Async lookup field, optional barcode scan | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |
| `PlexDatePickerWidget` | Compact date field with `onDateSelected` | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |
| `showPlexSelectionList` | Searchable single-select sheet | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |
| `PlexFormWidget` | Build a form from a `PlexForm` model and `PlexFormField` list | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |
| `PlexDataGrid` | Typed grid with sort, filter, group, freeze, edit, and export | [DataGrid](docs/guides/PlexDataGridGuide.md) |
| `PlexDataTable` | Existing Material table with search and print | [Tables](docs/guides/PlexTablesGuide.md) |
| `PlexDataTableWithPages` | Existing paginated Material table | [Tables](docs/guides/PlexTablesGuide.md) |
| `PlexAppBar` | Preferred-size app bar replacement | [Navigation](docs/guides/PlexNavigationGuide.md) |
| `PlexNavigationRail` | Side rail driven by `PlexRoute` destinations | [Navigation](docs/guides/PlexNavigationGuide.md) |
| `PlexHighlightWidget` | Corner badge around a child | [Navigation](docs/guides/PlexNavigationGuide.md) |
| `PlexCard` | Material card with optional tap and padding | [Layout](docs/guides/PlexLayoutGuide.md) |
| `PlexCardGlassEffect` | Frosted glass surface for login and dashboard | [Layout](docs/guides/PlexLayoutGuide.md) |
| `PlexBackground` | neoGlass backdrop behind shell screens | [Layout](docs/guides/PlexLayoutGuide.md) |
| `PlexDim` / `space*` | Shared spacing, type, and radius tokens | [Layout](docs/guides/PlexLayoutGuide.md) |
| `PlexInfoSheet` | Configurable info, error, or alert bottom sheet | [Feedback](docs/guides/PlexFeedbackGuide.md) |
| `PlexInfoDialog` | Configurable info, error, or alert dialog | [Feedback](docs/guides/PlexFeedbackGuide.md) |
| `context.showMessage` | Toast with `MessageType` and `MessageStyle` | [Feedback](docs/guides/PlexFeedbackGuide.md) |
| `PlexLoaderV1` | Three-arc spinner | [Loading](docs/guides/PlexLoadingGuide.md) |
| `PlexLoaderV2` | Lottie loader used by `PlexScreen` | [Loading](docs/guides/PlexLoadingGuide.md) |
| `PlexShimmer` | Shimmer placeholder over a child | [Loading](docs/guides/PlexLoadingGuide.md) |
| `PlexScreen` loading | `showLoading()` / `hideLoading()` overlay | [Loading](docs/guides/PlexLoadingGuide.md) |
| `PlexNetworkImage` | Cached network image on IO, `Image.network` on web | [Media](docs/guides/PlexMediaGuide.md) |
| `PlexChartGant` | Time-based Gantt chart from `GantTask` rows | [Media](docs/guides/PlexMediaGuide.md) |
| `PlexScanner` | Camera barcode and QR scanner | [Media](docs/guides/PlexMediaGuide.md) |
| `PlexWidget` | Rebuild a subtree from `PlexWidgetController` | [State](docs/guides/PlexStateGuide.md) |
| `PlexRx` | Observable value with `plexObs` and `plexRxWidget` | [State](docs/guides/PlexStateGuide.md) |
| `PlexApp` dashboard | Login, rail, theme menu, notifications | [Initialization](docs/guides/PlexAppInitializationGuide.md) |
| `injectSingleton` / `fromPlex` | Tag-based service lookup | [MVVM and DI](docs/guides/PlexMvvmDiGuide.md) |
| `PlexAdvanceDataTable` | Deprecated Syncfusion table | [Tables](docs/guides/PlexTablesGuide.md) |
| `PlexInputWidget` | Deprecated all-in-one input | [Forms and inputs](docs/guides/PlexFormsAndInputsGuide.md) |

---

## Example gallery

```sh
cd example
flutter pub get
flutter run
```

The gallery keeps the original flow: demo login, then catalog home. Any credentials work. After login, open **Foundations → Theme Studio** to switch presets, brightness, and density.

---

## Architecture

- **Shell**: `PlexApp` owns routing, session, and theme rebuilds
- **Screens**: extend `PlexScreen` / `PlexState` when you want loading and messaging helpers
- **Theme**: `PlexTheme.getThemeByBrightness` attaches `PlexThemeData`
- **Widgets**: form fields, grid, and feedback APIs are documented in `docs/guides/`

---

## Contributing

1. Fork the repository
2. Create a branch
3. Make the change
4. Open a pull request

See [`CONTRIBUTING.md`](CONTRIBUTING.md).

---

## License

MIT. See [`LICENSE`](LICENSE).
