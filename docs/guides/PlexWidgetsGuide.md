# Widgets

Token-styled building blocks. Import from `package:plex/plex_widgets/...` or from `package:plex/plex_package.dart` where re-exported (`PlexChart`, `PlexCalendar`, `PlexLookup`, `PlexTag`, `PlexMobileList`, `PlexMobileTally`, `PlexDataGrid`, `PlexChartGant`, dashboard barrel).

For tables see [PlexDataGridGuide.md](PlexDataGridGuide.md). For form fields see [PlexFormsGuide.md](PlexFormsGuide.md).

**Interloop Design** is not in the pub package.

## Index

| Widget | Source |
| --- | --- |
| `PlexFormFieldButton` | `lib/plex_widgets/plex_form_field_widgets.dart` |
| `PlexIconButton` | `lib/plex_widgets/plex_icon_button.dart` |
| `PlexBadge` | `lib/plex_widgets/plex_badge.dart` |
| `PlexAvatar` | `lib/plex_widgets/plex_avatar.dart` |
| `PlexCard` | `lib/plex_widgets/plex_card.dart` |
| `PlexCardGlassEffect` | `lib/plex_widgets/plex_card_glass.dart` |
| `PlexWidgetCard` | `lib/plex_widgets/plex_widget_card.dart` |
| `PlexAlert` | `lib/plex_widgets/plex_alert.dart` |
| `PlexProgressBar` | `lib/plex_widgets/plex_progress_bar.dart` |
| `PlexShimmer`, `PlexSkeleton` | `lib/plex_widgets/plex_shimmer.dart` |
| `PlexTabs`, `PlexTabPanel` | `lib/plex_widgets/plex_tabs.dart` |
| `PlexWizard` | `lib/plex_widgets/plex_wizard.dart` |
| `PlexChart` (incl. trellis) | `lib/plex_widgets/plex_chart.dart` |
| `PlexCalendar` | `lib/plex_widgets/plex_calendar.dart` |
| `PlexChartGant` / `PlexGanttChart` | `lib/plex_charts/plex_chart_gant.dart` |
| `PlexStatCard` / `PlexStatGrid` | `lib/plex_widgets/plex_stat_card.dart` |
| Dashboard barrel | `lib/plex_widgets/plex_dashboard_widgets.dart` |
| `PlexMiniTable` | `lib/plex_widgets/plex_mini_table.dart` |
| `PlexDataList` | `lib/plex_widgets/plex_data_list.dart` |
| `PlexActivityFeed` | `lib/plex_widgets/plex_activity_feed.dart` |
| `PlexMobileList`, `PlexMobileTally` | `lib/plex_widgets/plex_mobile_list.dart`, `lib/plex_widgets/plex_mobile_tally.dart` |

GitHub prefix: `https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/` + path above.

## Buttons

Example: [`example/lib/screens/ui_kit_buttons_screen.dart`](../../example/lib/screens/ui_kit_buttons_screen.dart)

```dart
enum PlexButtonType { elevated, text, outlined, filled, filledTonal, ink, danger }
enum PlexButtonSize { sm, md, lg }

PlexFormFieldButton(
  properties: const PlexFormFieldGeneric(title: 'Save', useMargin: false),
  buttonType: PlexButtonType.filled,
  size: PlexButtonSize.md,
  loading: false,
  expanded: false,
  buttonIcon: const Icon(Icons.check),
  buttonClick: () {},
)
```

[plex_form_field_widgets.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_form_field_widgets.dart) · `lib/plex_widgets/plex_form_field_widgets.dart`

## Icon button

```dart
enum PlexIconButtonVariant { ghost, solid, outline } // default ghost

PlexIconButton(
  icon: const Icon(Icons.more_vert),
  onPressed: () {},
  variant: PlexIconButtonVariant.ghost,
  size: PlexButtonSize.md,
  label: 'More',
  enabled: true,
)
```

[plex_icon_button.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_icon_button.dart) · `lib/plex_widgets/plex_icon_button.dart`

## Badge

```dart
enum PlexBadgeTone { neutral, info, success, warning, danger }
enum PlexBadgeAppearance { soft, solid, outline }

const PlexBadge(
  label: 'New',
  tone: PlexBadgeTone.info,
  appearance: PlexBadgeAppearance.soft,
  dot: false,
  square: false,
)
```

`label` is required.

[plex_badge.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_badge.dart) · `lib/plex_widgets/plex_badge.dart`

## Avatar

```dart
enum PlexAvatarStatus { online, busy, away, offline }

PlexAvatar(
  name: 'Ada Lovelace',
  size: 40,
  square: false,
  ring: false,
  status: PlexAvatarStatus.online,
  // image: NetworkImage('https://...'),
)
```

Initials from `PlexAvatar.initialsFor(name)`.

[plex_avatar.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_avatar.dart) · `lib/plex_widgets/plex_avatar.dart`

## Cards

Example: [`example/lib/screens/ui_kit_feedback_screen.dart`](../../example/lib/screens/ui_kit_feedback_screen.dart)

```dart
PlexCard(
  title: 'Invoice',
  subtitle: 'Due Friday',
  child: const Text('Body'),
  elevation: PlexDim.medium,
  cornerRadius: PlexDim.small,
  hover: false,
  flush: false,
)

PlexCardGlassEffect(child: const Text('Frosted'))

enum PlexWidgetCardTone { standard, brand, accent }

PlexWidgetCard(
  eyebrow: 'Ops',
  title: 'Queue',
  tone: PlexWidgetCardTone.standard,
  loading: false,
  empty: false,
  emptyTitle: 'No data yet',
  child: const Text('...'),
)
```

`PlexWidgetCard` is a dashboard shell. It is **not** the reactive `PlexWidget`.

[plex_card.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_card.dart) · [plex_card_glass.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_card_glass.dart) · [plex_widget_card.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_widget_card.dart)

## Alert

```dart
enum PlexAlertVariant { info, success, warning, danger }

PlexAlert(
  variant: PlexAlertVariant.info,
  title: 'Saved',
  message: 'Row updated.',
  onClose: () {},
)
```

[plex_alert.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_alert.dart) · `lib/plex_widgets/plex_alert.dart`

## Progress

```dart
enum PlexProgressBarSize { sm, md, lg }
enum PlexProgressBarTone { brand, info, success, warning, danger }

PlexProgressBar(
  value: 40,
  max: 100,
  label: 'Upload',
  showValue: true,
  size: PlexProgressBarSize.md,
  tone: PlexProgressBarTone.brand,
  indeterminate: false,
)

PlexProgressRing(value: 72, max: 100, size: 132, thickness: 12)
```

`PlexProgressRing` lives in `lib/plex_widgets/plex_stat_card.dart`.

[plex_progress_bar.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_progress_bar.dart)

## Shimmer

```dart
enum PlexShimmerDirection { leftToRight, rightToLeft, topToBottom, bottomToTop }

PlexShimmer(
  direction: PlexShimmerDirection.leftToRight,
  duration: const Duration(milliseconds: 1500),
  shimmerEffectCount: 0, // 0 = forever
  showShimmerEffect: true,
  child: const PlexSkeleton.line(width: 160),
)

const PlexSkeleton(height: 12);
const PlexSkeleton.circle(size: 40);
```

When `mainColor` / `secondaryColor` are null, tokens `surfaceSunken` / `surfaceHover` are used.

[plex_shimmer.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_shimmer.dart)

## Tabs

Example: [`example/lib/screens/ui_kit_tabs_screen.dart`](../../example/lib/screens/ui_kit_tabs_screen.dart)

Does not replace `PlexScreen.getTabBar`.

```dart
PlexTabs(
  initialIndex: 0,
  tabs: const [Tab(text: 'Open'), Tab(text: 'Closed')],
  children: const [
    PlexTabPanel(child: Text('Open')),
    PlexTabPanel(child: Text('Closed')),
  ],
)
```

`tabs.length` must equal `children.length`. If `controller` is null, wraps in `DefaultTabController`.

[plex_tabs.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_tabs.dart)

## Wizard

Example: [`example/lib/screens/ui_kit_wizard_screen.dart`](../../example/lib/screens/ui_kit_wizard_screen.dart)

```dart
enum PlexWizardAxis { horizontal, vertical } // default horizontal

PlexWizard(
  axis: PlexWizardAxis.horizontal,
  allowStepJump: false,
  onComplete: () {},
  onStepChanged: (i) {},
  steps: const [
    PlexWizardStep(title: 'Account', child: Text('Step 1')),
    PlexWizardStep(title: 'Review', optional: true, child: Text('Step 2')),
  ],
)
```

`steps` must be non-empty. `PlexWizardStep.validator` is `bool Function()?`. `allowStepJump: true` skips validators when tapping the rail.

[plex_wizard.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_wizard.dart)

## Chart (including trellis)

Example: [`example/lib/screens/ui_kit_chart_screen.dart`](../../example/lib/screens/ui_kit_chart_screen.dart)

```dart
enum PlexChartType { bar, line, pie, donut, scatter, combo, heatmap, trellis }

PlexChart(
  type: PlexChartType.bar,
  height: 240,
  labels: const ['Mon', 'Tue', 'Wed'],
  series: const [
    PlexChartSeries(name: 'A', data: [2, 4, 3]),
    PlexChartSeries(name: 'B', data: [1, 2, 5], mark: PlexChartType.line),
  ],
)

PlexChart(
  type: PlexChartType.trellis,
  trellis: true, // also facets when type is not trellis
  trellisInnerType: PlexChartType.bar,
  series: const [
    PlexChartSeries(name: 'East', data: [2, 4, 3]),
    PlexChartSeries(name: 'West', data: [1, 2, 5]),
  ],
)
```

`PlexChartSeries.mark` is used for `combo` and `trellis` (`bar` or `line`). Null combo default: first series bars, remaining lines. Trellis breakpoint is 520 logical pixels.

[plex_chart.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_chart.dart)

## Calendar

Example: [`example/lib/screens/ui_kit_calendar_screen.dart`](../../example/lib/screens/ui_kit_calendar_screen.dart)

```dart
enum PlexCalendarView { month, week, day, agenda }
enum PlexCalendarFrequency { daily, weekly }

PlexCalendar(
  view: PlexCalendarView.month,
  expandRecurrence: true,
  selected: DateTime.now(),
  onSelected: (day) {},
  events: [
    PlexCalendarEvent(
      id: '1',
      title: 'Standup',
      start: DateTime.now(),
      recurrence: PlexCalendarRecurrence.weekly(),
    ),
  ],
)
```

Not a replacement for `PlexFormFieldDate`. Occurrence ids are `'${event.id}#${yyyyMMdd}'`.

[plex_calendar.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_calendar.dart)

## Gantt

Example: [`example/lib/screens/plex_gantt_demo_screen.dart`](../../example/lib/screens/plex_gantt_demo_screen.dart)

```dart
PlexChartGant(
  chartStart: DateTime(2024, 6, 1, 8),
  chartEnd: DateTime(2024, 6, 1, 18),
  pixelsPerHour: 60,
  rowHeight: 48,
  barHeight: 32,
  showNowLine: true,
  enablePanZoom: true,
  tasks: [
    GantTask(
      id: '1',
      title: 'Design',
      start: DateTime(2024, 6, 1, 9),
      end: DateTime(2024, 6, 1, 12),
      color: Colors.blue,
    ),
  ],
)
```

`GantTask` asserts `start.isBefore(end)`. `typedef PlexGanttChart = PlexChartGant`.

[plex_chart_gant.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_charts/plex_chart_gant.dart)

## Stat / dashboard widgets

Example: [`example/lib/screens/ui_kit_dashboard_widgets_screen.dart`](../../example/lib/screens/ui_kit_dashboard_widgets_screen.dart)

Barrel: `lib/plex_widgets/plex_dashboard_widgets.dart` exports activity feed, data list, mini table, stat card, widget card.

```dart
enum PlexStatDirection { up, down, flat }
enum PlexStatSurface { standard, brand, accent }
enum PlexStatIconTone { info, success, warning, danger }
enum PlexStatStripe { brand, success, warning, danger }

PlexStatCard(
  label: 'Revenue',
  value: '12.4k',
  direction: PlexStatDirection.up,
  iconTone: PlexStatIconTone.info,
  tone: PlexStatSurface.standard,
)

PlexStatGrid(
  columns: 4,
  minWidth: 200,
  children: const [PlexStatTile(label: 'Open', value: '8')],
)
```

[plex_stat_card.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_stat_card.dart) · [plex_dashboard_widgets.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_dashboard_widgets.dart)

## Mini table

Does not replace `PlexDataGrid`.

```dart
enum PlexMiniTableAlign { left, center, right }
enum PlexMiniTableDensity { comfortable, compact }

PlexMiniTable(
  zebra: false,
  density: PlexMiniTableDensity.comfortable,
  emptyMessage: 'Nothing to show',
  columns: const [
    PlexMiniTableColumn(id: 'sku', header: 'SKU'),
    PlexMiniTableColumn(id: 'qty', header: 'Qty', numeric: true),
  ],
  rows: const [
    ['A-1', '12'],
  ],
)
```

[plex_mini_table.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_mini_table.dart)

## Data list

```dart
enum PlexDataListVariant { plain, ranked, people, icon, swatch, check }
enum PlexDataListDensity { comfortable, compact }
enum PlexDataListTone { neutral, info, success, warning, danger }
enum PlexDataListDirection { up, down, flat }

PlexDataList(
  variant: PlexDataListVariant.plain,
  divided: true,
  items: const [
    PlexDataListItem(title: 'Ada', subtitle: 'Owner'),
  ],
)
```

[plex_data_list.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_data_list.dart)

## Activity feed

```dart
enum PlexActivityTone { neutral, info, success, warning, danger, brand }

PlexActivityFeed(
  loading: false,
  groupByDay: true,
  emptyTitle: 'Nothing here yet',
  items: [
    PlexActivityItem(
      id: '1',
      title: 'Shipped',
      time: DateTime.now(),
      tone: PlexActivityTone.success,
    ),
  ],
)
```

[plex_activity_feed.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_activity_feed.dart)

## Mobile list and tally

Example: [`example/lib/screens/ui_kit_mobile_list_screen.dart`](../../example/lib/screens/ui_kit_mobile_list_screen.dart)

Qty is **parent-owned**. `PlexMobileList` only calls `onIncrement` / `onDecrement`.

```dart
PlexMobileList(
  items: const [
    PlexMobileTallyItem(id: 'sku-1', title: 'Bolt', qty: 2, unit: 'ea'),
  ],
  onIncrement: (item) {},
  onDecrement: (item) {},
)

PlexMobileTally(
  items: items,
  enableScanner: true,
  onIncrement: (item) {},
  onScanMatch: (item) {},
)
```

Default scan match: `code == item.id || code == item.barcode`. Override with `matchCode`.

[plex_mobile_list.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_mobile_list.dart) · [plex_mobile_tally.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_mobile_tally.dart)
