# PLEX guides

Guides for **PLEX 2.0.1-beta.14**, a Flutter UI framework for enterprise apps.

APIs documented here match `lib/` on [`feature/ui-revamp`](https://github.com/rehmnabdul/plex/tree/feature/ui-revamp). Source of truth: [`lib/`](https://github.com/rehmnabdul/plex/tree/feature/ui-revamp/lib).

**Repo:** [https://github.com/rehmnabdul/plex](https://github.com/rehmnabdul/plex)

## Guides

| Guide | Covers |
| --- | --- |
| [Library setup](PlexLibrarySetup.md) | Add `plex: 2.0.1-beta.14`, host `PlexApp` / `PlexAppInfo`, `PlexBrandConfig`, `themeFromColor`, logos, Material 3, platforms. |
| [Screens](PlexScreenGuide.md) | `PlexScreen` / `PlexState`, `PlexView`, `PlexRoute`, dashboard routes, and loaders. |
| [View model & reactivity](PlexViewModelGuide.md) | How state actually works: `PlexWidget` / `PlexWidgetController`, `PlexRx`, GetX, and `PlexViewModel`. |
| [Data grids](PlexDataGridGuide.md) | `PlexDataGrid` (sort, filter, group, freeze, edit, export via `PlexPrinter`) and the deprecated `PlexAdvanceDataTable` wrapper. |
| [Theme & brand](PlexThemeBrandGuide.md) | Tokens, `PlexBrandConfig`, `PlexThemeData`, `themeFromColor`, light/dark Material 3. |
| [Forms](PlexFormsGuide.md) | `PlexFormField*` (input, date, dropdown, multi-select, autocomplete, checkbox, switch, button), `PlexForm` / `PlexFormWidget`, lookup, tags. |
| [Login & dashboard](PlexLoginDashboardGuide.md) | Split login default (`PlexLoginLayout.split` / `centered`), `PlexDashboardConfig`, rail, `PlexAppBar`. |
| [Widgets](PlexWidgetsGuide.md) | Buttons, icon button, badge, avatar, cards, alert, progress, shimmer, tabs, wizard, chart (trellis), calendar, Gantt, stat/dashboard, mini table, data list, activity feed, mobile list/tally. |

## Example app

Runnable demos (repo-relative from this folder):

- [`example/lib/main.dart`](../../example/lib/main.dart) — `PlexApp` entry, routes, brand
- [`example/lib/screens/`](../../example/lib/screens/) — screen-by-screen kit demos

On GitHub: [`example/lib/main.dart`](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/example/lib/main.dart) · [`example/lib/screens/`](https://github.com/rehmnabdul/plex/tree/feature/ui-revamp/example/lib/screens)

## Design baseline

**Interloop Design** is a git-tracked design baseline at the repo root. It is **not** included in the published pub package (`.pubignore`). Do not treat it as a runtime dependency. These guides do not use Interloop branding or logos.
