## 1.0.14

### Fix
- Measure `PlexDataGrid` auto-row custom cells with `Material`, `Localizations`, and `Overlay` so `Chip`, `IconButton`, `Tooltip`, and `PopupMenuButton` cells no longer throw during height measurement

## 1.0.13

### New
- Add a `PlexDataGrid` column filter popup with sort, clear, text filters, and searchable distinct values

### Updates
- Apply `PlexDataGrid` text conditions and selected distinct values together on the same column
- Select matching distinct values as the column value search text changes and hide the other rows immediately
- Grow `PlexDataGrid` auto header and row height so wrapped titles, default cells, and custom cells stay fully visible
- Include filter, sort, and group header chrome in `PlexDataGrid` auto width and wrap measurement
- Measure `PlexDataGrid` auto text with the ambient text scale

## 1.0.12

### New
- Add opt-in browser-style dashboard tabs with `PlexDashboardConfig.enableDashboardTabs`
- Open each internal dashboard page in its own tab from the rail, drawer, bottom navigation, or `navigateOnDashboard`
- Keep open tabs mounted so page state survives tab switches
- Add `PlexDashboardTabBar` for the dashboard tab strip

### Updates
- Highlight the side menu from the active dashboard tab when tabs are enabled
- Reopen the default dashboard route when the last tab is closed
- Route bottom-navigation overflow items through the same dashboard navigation path as the rail and drawer
- Keep dashboard tab fills transparent, place the close icon at the start of each tab, and make the whole tab clickable
- Draw a highlight border on the active dashboard tab and a light border on inactive tabs
- Make dashboard tabs larger and easier to read
- Right-click a dashboard tab to close this tab, other tabs, all tabs, left tabs, or right tabs
- Show `PlexDataGrid` column filters by default. Hide them with `showColumnFilters: false`
- Choose a `PlexDataGrid` column filter match from a menu instead of cycling modes
- Use left and right chevrons for `PlexDataGrid` less-than and greater-than column filters

### Notes
- `enableDashboardTabs` defaults to `false`, so existing apps keep the current single-page dashboard
- `PlexDataGrid.showColumnFilters` now defaults to `true`. Existing grids gain a per-column filter row unless they set the flag to `false`
- External dashboard routes still open on the navigator stack and do not create tabs
- Open tabs stay in memory for the current dashboard session and are cleared on logout or restart
- With tabs enabled, dashboard pages stay alive until their tab is closed

## 1.0.11

### New
- Match Plex density to Flutter's three named levels: `PlexDensity.standard`, `PlexDensity.comfortable`, and `PlexDensity.compact`
- Add a Comfortable middle density between Standard and Compact in profile settings, Theme Studio, and `PlexDataGrid`

### Updates
- Default density is now `PlexDensity.standard`, which keeps the previous loosest layout
- Persist `UseDensity` as `0` standard, `1` compact, and `2` comfortable. Stored `0` stays the loosest layout
- Map Standard / Comfortable / Compact to `VisualDensity.standard` / `.comfortable` / `.compact`
- Set `PlexDataGrid` row heights to 44 / 40 / 34 and header heights to 44 / 41 / 38
- Cycle the data-grid density toggle through all three levels
- Remove the "Profile and settings" title from the top of the profile dialog

### Notes
- `PlexDensity.comfortable` previously meant the loosest layout. It now means Flutter's middle density
- Apps that set `PlexDensity.comfortable` explicitly now get the middle spacing. Use `PlexDensity.standard` for the previous default look

## 1.0.10

### New
- Add a profile and settings dialog opened from the dashboard user capsule
- Add appearance controls for theme preset, custom seed, brightness, density, and motion
- Add `PlexProfileSettingsScreen` and `showPlexProfileSettingsDialog`

### Updates
- Move dashboard appearance menus into the profile settings dialog
- Keep the dashboard app bar focused on the user capsule and existing actions

## 1.0.9

### New
- Add named theme presets, custom seed colors, density switching, and `PlexBrandConfig` overlays persisted through `PlexTheme`
- Add dashboard theme preset and density menus
- Add widget usage guides under `docs/guides/`
- Replace the example app with a gallery catalog, Theme Studio, and gallery screenshots

### Updates
- Plex themes always use Material 3. Material 2 is no longer a runtime option
- Remove Material-version APIs: `PlexApp.forceMaterial3`, `PlexDashboardConfig.showMaterialSwitch`, `PlexTheme.applyMaterial3`, `PlexTheme.isMaterial3`, `PlexTheme.setMaterial3`, and `PlexTheme.material3Key`
- Remove the dashboard Material 3 switch
- Ignore a leftover `UseMaterial3` preference so existing installs move to Material 3
- Build separate light and dark color schemes from `themeFromImage`
- Make `PlexNavigationRail` scroll when the available height is finite

### Notes
- Apps that passed `forceMaterial3:` or `showMaterialSwitch:`, or called the Material 3 persist/apply APIs, must drop those call sites
- `PlexTheme.appTheme` is still supported. Plex now forces Material 3 on that custom theme
- `PlexDashboardScreen` no longer takes a Material-version callback

## 1.0.8

### Updates
- Raise the pub.dev score by clearing static analysis and formatter issues, documenting public APIs, and adding `repository`, `issue_tracker`, and `topics` to `pubspec.yaml`
- Upgrade direct dependencies: `cached_network_image` 4.1.2, `connectivity_plus` 7.3.2, `file_saver` 0.9.1, `mobile_scanner` 7.5.1, `toastification` 3.2.2, and Syncfusion packages 36.1.30
- Make the web import graph WASM-safe with conditional IO/web implementations for filesystem helpers, Sembast, network images, and SignalR
- Relicense Plex from GPL-3.0 to the MIT License so apps can use the package, including in closed-source and commercial products
- Fix the example package path so it resolves from this repository

### Notes
- `PlexNetworkImage` caches images on IO platforms and uses `Image.network` on web
- Native SignalR still uses `signalr_netcore`. Web and WASM use a JSON WebSocket client
- `file_saver` 0.9 uses `fileExtension` instead of `ext`
- Public constructors for existing tables and screens are unchanged

## 1.0.7

### New
- Add `PlexDataGrid<T>`, a typed first-party table with sort, search, per-column filters, grouping, summaries, freeze panes, in-place edit, size modes, and toolbar CSV / Excel / PDF export
- Add `PlexDataGridColumn<T>` (`id`, `title`, `value`, optional `cell` / `cellStyle`, `editable`, width and size-mode overrides)
- Add supporting grid types: `PlexDataGridSelectionMode`, `PlexDataGridSort`, `PlexDataGridCellStyle`, `PlexDataGridColumnSizeMode`, `PlexDataGridRowSizeMode`, `PlexDataGridFilterMatch`, `PlexDataGridGroup`, `PlexDataGridSummaryCell`
- Add theme tokens used by the grid: `PlexThemeData`, `PlexColorTokens`, `PlexDensity` / `PlexBrandConfig`. `PlexTheme.getThemeByBrightness` attaches `PlexThemeData` so the grid follows the app seed and brightness
- Add `PlexIconButton` and `PlexButtonSize` (`sm` / `md` / `lg`) for grid toolbar actions
- Add Plex-owned export helpers on `PlexPrinter`: `buildCsv`, `printCsv`, `saveCsvFile`, `printPdf`, `buildTablePdf`, `buildExcelBytes`
- Add `PlexXlsx`, a minimal OOXML writer used by DataGrid Excel export
- Add example route **Tables → PlexDataGrid** (`example/lib/screens/plex_data_grid_demo_screen.dart`)
- Add usage guide: `docs/guides/PlexDataGridGuide.md`

### Updates
- Additive dimension steps: `PlexDim.smallMedium` / `largeMinus` / `largePlus` / `extraLargeMinus` (and related extras), `PlexFontSize.caption` / `body` / `bodyLarge` / `title`, and `PlexRadius`
- Direct dependency: `archive` (required by `PlexXlsx`)
- Existing tables are unchanged:
  - `PlexAdvanceDataTable` still uses Syncfusion DataGrid
  - `PlexDataTable` and `PlexDataTableWithPages` still export Excel through Syncfusion `PlexPrinter.printExcel`

### Notes
- Prefer `PlexDataGrid` for new tables. Import `package:plex/plex_widgets/plex_data_grid.dart`
- DataGrid Excel on 1.0.7 uses PlexXlsx (`buildExcelBytes` + `saveExcelFile`), not Syncfusion
- DataGrid export reads column `value`, not custom `cell` widgets
- Auto column/row sizing samples the current page only
- No breaking change to existing table constructors

## 1.0.6

### Breaking
- Require Dart `^3.14.0` and Flutter `>=3.50.1`
- Migrate Material/Cupertino APIs to `package:material_ui` and `package:cupertino_ui`
- Apps still using `package:flutter/material.dart` must migrate or add compatibility handling; `ThemeData` / `ThemeMode` from the two libraries are distinct types

### Updates
- Replace `GetMaterialApp` with `MaterialApp` wired to GetX navigation
- Apply `dart fix` cleanups (`withOpacity` -> `withValues`, deprecated members, unused imports)
- Size reduction: published archive no longer includes local `build/` output and generated platform files (dry-run size dropped from 18 MB to 925 KB)

## 1.0.5

### Updates
- `PlexNetworking` now treats all HTTP 2xx responses as success (previously only `200`)
- `PlexSuccess` now includes the HTTP status code from the response
- `PlexCalls` returns the actual HTTP status code in `PlexApiResult.code` on success
- Empty API response body (`""`) is returned as `null` instead of being parsed

## 1.0.4

### New
- Add `downloadBytes` in `PlexNetworking` and `PlexCalls` to download binary content into memory as `Uint8List` (no disk write)
- Add `PlexSuccess.bytes` constructor for raw byte responses without JSON decoding

## 1.0.3

### Updates
- `PlexScanner` now supports web (mobile and desktop browser camera)
- Hide torch toggle on web where flash is unavailable

## 1.0.2

### Fix
- Fix Time Out Issues In `PlexNetworking` -> `Get` Request

## 1.0.1

### Fix
- Compatibility issue with flutter 3.38.5

## 1.0.0

### Updates
- Fix Bug In `DashboardScreen` screen

## 0.9.9

### Updates
- Add `extLargeScreen` in `PlexScreen` and `isExtLargeScreen(BuildContext context)`

## 0.9.8

### Updates
- Auto Close `PlexInfoSheetAction` when any action `onPress` button is null
- Add action `Key, Icon, ButtonStyle, FocusNode` in `PlexInfoSheetAction` for all the actions

## 0.9.7

### Updates
- Update `PlexInfoSheetAction` on-pressed event to `async`. Return `true` to automatically close the sheet.
- Use `PlexInfoSheetAction` actions button type by overriding `actionType`, `okButtonType` and `cancelButtonType`

## 0.9.6

### Updates
- Set the `useBackground: true` in `PlexLoginConfig` & `PlexDashboardConfig` to create a background 
- `backgroundType: PlexBackgroundType.neoGlass` will set the type of background you want to set. Currently only support one type of background
- You can use this in any `PlexScreen` widget in your implementation to use background there.
- Use `PlexCardGlass` to use glass background card.

### Added
- `PlexAppBar` has been added in the library to customize view and use it anywhere as a widget.

## 0.9.5

### Added
- Cancellable messages `context.hideMessageById()`

## 0.9.4

### Added
- New `PlexInfoSheet` utility for showing highly configurable bottom sheets (info, error, alert, custom actions, etc.). Demo screen in the example project demonstrating all usage patterns of `PlexInfoSheet`.

## 0.9.3

### Updates
* Code refactoring
* Fix Issues

## 0.9.2

### Updates
* Bug Fix `PlexFormFieldWidgets`
* Add Custom Grouping Summary `customGroupingSummary`

## 0.9.1

### Updates
* `PlexFormFieldWidgets` Fix Size Bug
* `PlexAdvanceDataTable` Fix Size Bug

## 0.9.0

### Updates
* `PlexFormFieldButton` show space on right when its icon only button. Fixed the UI bug

## 0.8.9

### Updates
* Fix `PlexFormFieldDate` parameter `cancellable`

## 0.8.8

### Updates
* Improve some properties in `PlexCard`
* Add new text button type in `PlexFornFieldTextButton`

## 0.8.7

### Improvements
* Add new widget in widgets library named `PlexCard`. Simplifies the card view usage and enhanced controls over UI

## 0.8.6

### Updates
* UI Updates In Dashboard Screen NavigationRail. Use `PlexDashboardConfig.navigationRailElevation` to customize its elevation

## 0.8.5

### Updates
* Add Alerts UI on dashboard. Use `PlexApp.app.updateDashboardUIAlert(**Any Widget**);` to show alert view on all dashboard screens

## 0.8.4

### Updates
* Bug fix in `PlexFormFieldInput`. UI was crashing when `isPassword = true`

## 0.8.3

### Updates
* Add Max Lines and Min Lines in `PlexFormFieldInput`
* Add property to hide and show check box column in `PlexAdvanceDataTable`

## 0.8.2

### Updates
* Add Search Delay While User Is Typing In `PlexFormFieldAutoComplete` widget by using `inputDelay`. Default value is `1000ms`. 
* 

## 0.8.1

### Updates
* Bug Fixes `Plex.to` Navigation

## 0.8.0

### Updates
* Bug Fixes In BarCode Scanning
* Use `PlexScanner` to scan QR code and Bar Codes In Any Application

## 0.7.9

### Updates
* Change BarCode scanning, We can scan QR and BarCode both in PlexAutoCompleteField and selection lists

## 0.7.8

### Updates
* Add BarCode scanning option in PlexAutoCompleteField and selection lists

## 0.7.7

### Updates
* Fix bugs in `PlexFormFieldDropdown` UI

## 0.7.6

### Updates
* Add clear button on `PlexFormFieldDropdown`. To enable use `showClearButton = true` while calling its constructor 
* In `PlexWidgetController` use `onUpdate` to get update events as a callback with both `T previous` and `T updated` value in the callback

## 0.7.5

### Updates
* Add request execution time in `PlexNetworking` 

## 0.7.4

### Updates
* Deprecated the implementation of `PlexInputWidget` in favor of `PlexFormFieldInput`, `PlexFormFieldDate`, `PlexFormFieldDropdown`, `PlexFormFieldMultiSelect`, `PlexFormFieldAutoComplete` and `PlexFormFieldButton` widgets.

## 0.7.3

### Updates
* Add Microsoft SignalR Implementation. Use `await PlexSignalR.instance.start();`

## 0.7.2

### Updates
* Add Loading Indicator in `PlexFormFieldAutoComplete` and `showAutoCompleteSelectionList(...)` while its loading items asynchronously

## 0.7.1

### Updates
* Fix Bug in `PlexNetworking`. Header overridden by null for some cases  

## 0.7.0

### Updates
* Fix Bug in `PlexNetworking`. Custom header is overridden by global headers 

## 0.6.9

### Updates
* Use `external = true` in `PlexRoute` in `PlexDashboardConfig` to make the screen appear out of dashboard as external screen i.e. `PlexRoute(external: true, ...)`

## 0.6.8

### Updates
* Add `PlexView` widget as well as `PlexViewViewModel` to use in the following view.
* Customize loading view background color by using `` 

## 0.6.7

### Updates
* Customize the selection widget for `PlexInputWidget.multiselect` by using `customMultiSelectedWidget`

## 0.6.6

### Updates
* Add `noDataText` in `PlexInputWidget`

### Improvements
* Added multiple form input widgets in the `plex`. You can use them by typing `PlexFormField...` in the code

## 0.6.5

### Updates
* Add custom widgets above login button on Login Screen

## 0.6.4

### Updates
* Add custom widgets in `PlexAdvanceDataTable` by using `customWidgets`

## 0.6.3

### Updates
* Add method to find index of a particular route i.e. `PlexApp.app.dashboardConfig!.indexOfRoute('/route')`


## 0.6.2

### Updates
* Add Custom Focus On `PlexInputWidget`

## 0.6.1

### Updates
* Add tool tip for tag description in `PlexRoute` by using `tagDescription`
* Update `newTag` to `tag` and all tag related parameters

## 0.6.0

### Updates
* Make `PlexApp` to forcefully use `material3` design by using parameter `forceMaterial3` in `PlexApp`

## 0.5.9

### Updates
* Add exception when dependency injection failed to load object
* Make `showMessage` available all over the application
* Add change background color, text color for `Tag` in `PlexRoute`
* Enable old and new design for `Navigation Rail` on `PlexDashboardScreen` 
* Enable disable button in `PlexInputWidget`
* Make Focus `PlexInputWidget` focusable and add parameter to control focus by developer

## 0.5.8

### Updates
* Change `Dim` name to `PlexDim`
* Add `PlexFontSize` in library to manage font sizes
* Add `Tag` option in `PlexRute` to indicate the new or changes page in dashboard

## 0.5.7

### Updates
* Update the `NavigationRail` to `PlexNavigationRail` in `PlexDashboardScreen` 

## 0.5.6

### Updates
* Fix on value update callbacks for MultiSelect 

## 0.5.5

### Updates
* Add customizable in app messages in `Plex`. Use `context.showMessage("Your Message")` and explore other options too 

## 0.5.4

### Updates
* In `PlexAdvanceDataTable` fix column width adjustment in case of custom widget 

## 0.5.3

### Updates
* You can enable or disable sorting and filtering controls in `PlexAdvanceDataTable` by using `PlexDataTableHeaderCell.text(..., showOrderByControl: false, showFilterControl: false)`

## 0.5.2

### Fixes
* Fix the `PlexInputWidget` multiselection UI Bug

## 0.5.1

### Update
* To update UI from Form add `BuildContext` in `getFields(State<StatefulWidget>)` method of class `PlexForm` 

## 0.5.0

### Fixes
* Fix scroll in `PlexAdvanceDataTable`

## 0.4.9

### Fixes
* Update Remember User UI On Login Screen

## 0.4.8

### Updates
* Add remember user functionality in `Plex Login Screen`

### Fix
* Bug fix when calling `isNetworkAvailable()` utility function

## 0.4.7

### Updates
* Bug Fix in `PlexNetworking.isNetworkAvailable()`

## 0.4.6

### Feature
* Check network available or not `PlexNetworking.isNetworkAvailable()`

### Updates
* `PlexNetworking` will return No Network Error Before Sending API Call

## 0.4.5

### Updates
* Update Libraries and Dependencies

## 0.4.4

### New Feature
* Initial route can also be set by login user by overriding `getInitialPath()` in `UserModel` which is implementing `PlexUse` 

## 0.4.3

### New Feature
* Add `POST` api support with `Multipart Body`

## 0.4.2

### Updates
* Remove `PlexDataTable` and `PlexDataTableWithPages` Deprecation

## 0.4.1

### New Feature
* Add Notification in `PlexDashboard` screen. Enable `enableNotifications = true` in `PlexDashboardConfig`. Get and set notifications can be used by `PlexApp.app.getNotifications();` and `PlexApp.app.setNotifications(List<PlexNotification> notifications);` respectively.
* Add `AutoCompleteInput` Field. Just Use `PlexInputWidget` with type `PlexInputWidgetType.typeAutoComplete`. 

### New Utilities
* In `PlexAdvanceDataTable` you can initialize grouping by `initialColumnGroup`
* Groups can be auto expand or collapse by default using `autoExpandGroups` in `PlexAdvanceDataTable`
* Custom group summary can be set using `groupSummary` in `PlexAdvanceDataTable` you can initialize grouping by `initialColumnGroup`
* Group summary can have custom format by overriding `groupSummaryFormate` in `PlexAdvanceDataTable`
* If `PlexWidgetController` is of `num` type. You can call `controller.increment()` or `controller.decrement()`

### Issues & Bugs Fixes
* Print `Exceptions` on console if `ViewModel` state is undefined, and it tries to update UI

---

## 0.4.0

### New Feature
* Add `PlexViewModel` to help achieve `MVVM` pattern in the application and reduce boilerplate code

### New Utilities
* Add new storage in preferences `PlexSp.setList(key, value)` and `PlexSp.getList(key)`
* Add functions to check size of screen `isSmallScreen(context)`, `isMediumScreen(context)` and `isLargeScreen(context)` 

### Issues & Bugs Fixes
* Fix UI errors in `PlexAdvanceDataTable` on `small` and `medium` sized screens

---

## 0.3.21

* Add optional custom `HttpOverrides` implementation 
* Make `PlexUser` and `PlexForm` as `mixin class` 

---

## 0.3.20

* Update Dependency Injection, You can use it without and with tag now

---

## 0.3.19

* Update Dependency Injection: `injectFactory((parm) => object, tag: 'anyTag')` and get it anywhere by `var obj = fromPlex<Type>('tagName', parm: null)`
* Add new builder DI for singleton: `injectSingeltonLazy((parm) => object, tag: 'anyTag')`

---

## 0.3.18

* Add Dependency Injection in `plex`. Inject any dependency by `injectSingelton({object}, tag: 'anyTag')` or by `injectFactory(() => object, tag: 'anyTag')` and get it anywhere by `var obj = fromPlex<Type>('tagName')`
* You can now show,hide and check loading on dashboard screen by using `PlexApp.app.showDashboardLoading()`, `PlexApp.app.hideDashboardLoading()` and `PlexApp.app.isDashboardLoading()` respectively.
* Add Brightness Mode option as `System`, `Light` and `Dark`
* Add auto code generation for model. Add part `part '{modelName}.plex.dart';` and annotation `@plexAnnotationModel` and run command in terminal `flutter pub run build_runner build --delete-conflicting-outputs`. It will create `copy()` and `asString()` function automatically for you.

---

## 0.3.17

* Bug Fix in MultiSelection List

---

## 0.3.16

* Add two new types for `PlexInputWidget` first `PlexInputWidgetType.typeTime` and second is `PlexInputWidgetType.typeDateTime`
* Highlight the selected menu in side rail in `PlexDashboardScreen`

---

## 0.3.15

* Update `Group Icon` in `PlexAdvanceDataTable`

---

## 0.3.14

* Add `Group Columns` data in `PlexAdvanceDataTable`

---

## 0.3.13

* Add `PlexAdvanceDataTable` in the library
* Add `PDF` print in the library

---

## 0.3.12

* Bug fix in `PlexNetworking`
* Add animations in UI
* Create `Date.toDateString()` and `Date.toDateTimeString()` extension functions
* Add Improvements in Input fields

---

## 0.3.11

* Make `PlexInputWidget.dropdown` scrollable and fix hidden beneath the `keyboard`

---

## 0.3.10

* Add custom theme for Application by using static theme `PlexTheme.apptheme = ThemeData(Custom Theme Data...)`

---

## 0.3.9

* Use `PlexTheme.appTextyTheme = GoogleFonts.outfitTextTheme();` to override any text theme for the application.

---

## 0.3.8

* Fix Bug In `PlexNetworking`. Show error when API response is not an `object` and is `String` instead.

---

## 0.3.7

* Add `BuildContext` in `appbarActions` in `PlexDashboardConfig`.

---

## 0.3.6

* Add `BuildContext` in `navigationRailTopWidgets` and `navigationRailBottomWidgets` in `PlexDashboardConfig`.

---

## 0.3.5

* Add `enableCopy` in `PlexTable` & `PlexDataTableWithPages` to enable and disable copy text from eny cell.

---

## 0.3.4

* Add `navigationRailBackgroundColor`, `navigationRailBottomWidgets`, `navigationRailTopWidgets`, `hideNavigationRailVersionInfo`, `hideNavigationRailLogo`, `hideNavigationRailLogoHeight`, `hideNavigationRailLogoWidth` in `PlexDashboardConfig`
* Update Multiselect selection layout (`PlexInputWidgetType.typeMultiSelect`) for `PlexInputWidget`. Add `Chips` in selection view.
* Set `basePath` for `PlexNetworking` is optional.

---

## 0.3.3

* Add User Image Caching In the Dashboard
* Add Download File in `PlexNetworking` You can download any file using function `downloadFile`

---

## 0.3.2

* Fix bug in `POST` call. If post body is empty the `API` didn't send the call to server
* Add more extensions to List, String and DateTime.
* Update Documentations

---

## 0.3.1

* Add colorful loader in the `PlexScreen.showLoading()`
* Make colorful loader available in public API. You can use it by `PlexLoader()` anywhere.

---

## 0.3.0

* Add `AboutDialog` when click on version name in dashboard screen `appbar` actions.
* You can show `AboutDialog` anywhere by calling `PlexApp.app.showAboutDialogue(context);`. 
* About dialog get information from `PlexAppInfo` which is initialized when we create `PlexApp`.
* Add `PlexUser.getPictureUrl()`. You can override this functions to return image `URL` to be diaplayed on dashboard instead it will display user's name initials as user icon.

---

## 0.2.9

* Add Optional Input Action and KeyboardType in `PlexForm`. Can be accessed by `PlexFormField.input(this.inputType, this.inputAction)`

---

## 0.2.8

* You can add more menu in the dashboard app bar by accessing and adding `MenuItemButton` in the `appbarActions` list in the `dashboardConfig` of application
* You can `Hide` and `Show` theme controls by accessing dashboard `showThemeSwitch`, `showBrightnessSwitch` and `showMaterialSwitch` controls
* Fix Bug: Stop Dashboard Screen `onBackPress` and show error `404`
* Decrease font size of `BottomNavigationBar` on dashboard
* Add `shortTile` in `PlexRoute`. So that `Plex` can use this text when there is shortage of space. If not available it will use `title` instead automatically
* On LoggedIn user thumbnail hover, user full name will be shown as tooltip 
* Add Platform OS function `getPlatformName()`

---

## 0.2.7

* Fix exception when show message and widget is expired or unmounted

---

## 0.2.6

* Add `copyToClipboard('Your Text', showCopiedInfo = true)` function. Second argument is optional

---

## 0.2.5

* Add `PlexDataTableWithPages` widget. With this widget you can display large amount of data. Usage is same as `PlexDataTable`

---

## 0.2.4

* Make Dashboard `NavigationRail` scrollable

---

## 0.2.3

* Navigate to other dashboard screen by using `PlexApp.app.dashboardConfig?.navigateOnDashboard(index: 0);`
* Make version not visible if not given. Previously displaying `null`

---

## 0.2.2

* Dropdown field show preselection highlighted
* Print button can be hide in `PlexDataTable` by using `enablePrint` just like `enableSearch`

---

## 0.2.1

* Move `appLogo`, `appLogoDark` and `initialRoute` to `PlexAppInfo`
* Add `SideNavigation` header

---

## 0.2.0

* More than `5` menu items will be clubbed in `Mobile-View` and when user can navigate there by click `More` button
* Add `UserIcons` on top right of dashboard screen with name. Name will be hidden on small screens.

---

## 0.1.9

* Add `enableSerach` control in `PlexDataTable` to hide and show the search controls
* Add `PlexAppInfo` in the `PlexApp`. Use `appInfo` instead `title` in the `PlexApp`
* Add version info in `PlexLoginScreen` and `PlexDashboardScreen` top right menu
* Add `debugUsername` and `debugPassword` field in `PlexLoginConfig`, so `username` and `password` field appears pre-filled in debug mode for testing only

---

## 0.1.8

* Add `onLogout` Callback in `PlexApp` for post logout operations i.e. deleting some data etc

---

## 0.1.7

* Add `columnSpacing` Style In `PlexDataTable`

---

## 0.1.6

* Fix Bug In `PlexWidget`

---

## 0.1.5

* Formatting Code
* Remove Redundant Imports

---

## 0.1.4

* Fix Bug

---

## 0.1.3

* Fix PlexNetworking Bugs

---

## 0.1.2

* Updates in UI and Improvements
* Add Networking in the Library

---

## 0.1.1

* Update UI and Improvements
* Update Documentations

---

## 0.1.0

* Updates in `PlexDataTable`
* Bug Fixes and Improvements in `UI`
* Update dependencies to the latest available

---

## 0.0.9

* Update `PlexInputWidget` properties
* Make `Plex` usable without using `PlexApp`

---

## 0.0.8

* Add more documentations
* Updates and minor bug fixes

---

## 0.0.7

* Add documentations
* Update packages to latest versions
* Add examples to the code
* Add licence

---

## 0.0.6

* Major updates on design and theming
* Added `Material-3` in app
* Add `Dark Mode` in the application
* And many bug improvements and updates

---

## 0.0.5

* Add `InputAction` in the `PlexInputWidget`. By default, it will go to next text field.

---

## 0.0.4

* Fix bug in `PlexDataPicker`, crashes app when clear date if it's not already selected

---

## 0.0.3

* Fix `itemAsString` and mark it as not required

---

## 0.0.2

* Add default implementation for item as string
* Add default parameter names for callback functions

---

## 0.0.1

* Initial Build