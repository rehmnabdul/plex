# Data grid

`PlexDataGrid<T>` is the table engine: typed columns, sort, search, per-column filters, grouping, summaries, freeze panes, in-place edit, size modes, and toolbar export. **CSV, Excel, and PDF export default to `true`.**

`PlexAdvanceDataTable` is a **deprecated** compatibility wrapper around `PlexDataGrid`. Prefer `PlexDataGrid` for new tables.

**Interloop Design** is not in the pub package.

## Source

| Type | Repo path | GitHub (`feature/ui-revamp`) |
| --- | --- | --- |
| `PlexDataGrid` and column/sort/filter/group types | `lib/plex_widgets/plex_data_grid.dart` | [plex_data_grid.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_data_grid.dart) |
| `PlexAdvanceDataTable`, `WidthMode`, header/cell models | `lib/plex_widgets/plex_adv_data_table.dart` | [plex_adv_data_table.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_adv_data_table.dart) |
| `PlexAdvanceDataTableAdapter` | `lib/plex_widgets/plex_advance_data_table_adapter.dart` | [plex_advance_data_table_adapter.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_widgets/plex_advance_data_table_adapter.dart) |
| `PlexPrinter` | `lib/plex_utils/plex_printer.dart` | [plex_printer.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_utils/plex_printer.dart) |
| `PlexDensity` | `lib/plex_theme/plex_brand_config.dart` | [plex_brand_config.dart](https://github.com/rehmnabdul/plex/blob/feature/ui-revamp/lib/plex_theme/plex_brand_config.dart) |

Example screens:

- [`example/lib/screens/plex_data_grid_demo_screen.dart`](../../example/lib/screens/plex_data_grid_demo_screen.dart)
- [`example/lib/screens/table_demo_screens.dart`](../../example/lib/screens/table_demo_screens.dart)

## 1. Minimal grid

```dart
import 'package:flutter/material.dart';
import 'package:plex/plex_widgets/plex_data_grid.dart';

class OrderRow {
  const OrderRow(this.id, this.customer, this.total);
  final int id;
  final String customer;
  final double total;
}

class OrdersGrid extends StatelessWidget {
  const OrdersGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return PlexDataGrid<OrderRow>(
      title: 'Orders',
      subtitle: 'Open invoices',
      columns: [
        PlexDataGridColumn<OrderRow>(
          id: 'id',
          title: 'ID',
          numeric: true,
          value: (row) => row.id,
        ),
        PlexDataGridColumn<OrderRow>(
          id: 'customer',
          title: 'Customer',
          value: (row) => row.customer,
        ),
        PlexDataGridColumn<OrderRow>(
          id: 'total',
          title: 'Total',
          numeric: true,
          value: (row) => row.total,
        ),
      ],
      rows: const [
        OrderRow(1, 'Ada', 120),
        OrderRow(2, 'Linus', 80),
      ],
    );
  }
}
```

`PlexDataGrid` required: `columns`, `rows`. `pageSize` must be `> 0` (default `25`).

## 2. Columns: value, cell, styles

`PlexDataGridColumn` required: `id`, `title`, `value`.

| Field | Default | Notes |
| --- | --- | --- |
| `value` | required | `Object? Function(T row)` — sort, search, filter, CSV/Excel/PDF |
| `cell` | `null` | Custom widget; does not replace `value` for export |
| `cellStyle` | `null` | `PlexDataGridCellStyle? Function(T row)` for the default text cell |
| `sortable` / `searchable` / `filterable` / `groupable` | `true` | |
| `numeric` | `false` | Tabular figures |
| `width` | `null` → 160 when mode is `fixed` | |
| `sizeMode` | `null` → grid `columnSizeMode` | |
| `minWidth` / `maxWidth` | unset auto-fit ~48 / ~480 | |
| `flex` | `1` | Share for `fill` |
| `rowSizeMode` | `null` → grid `rowSizeMode` | |
| `editable` | `false` | Default text cells only |

`PlexDataGridCellStyle`: `color`, `backgroundColor`, `fontSize`, `fontWeight`, `textAlign`. `merge` lets per-cell style overlay `PlexDataGrid.rowStyle`.

```dart
PlexDataGridColumn<OrderRow>(
  id: 'total',
  title: 'Total',
  numeric: true,
  value: (row) => row.total,
  cellStyle: (row) => PlexDataGridCellStyle(
    fontWeight: FontWeight.w600,
    color: row.total < 100 ? Colors.red : null,
  ),
  cell: (context, row) => Text('\$${row.total}'),
)
```

## 3. Sort

```dart
enum PlexDataGridSortDirection { ascending, descending }

class PlexDataGridSort {
  const PlexDataGridSort({required this.columnId, required this.direction});
}
```

Header tap cycles ascending → descending → unsorted. Listen with `onSort: (PlexDataGridSort? sort) {}`.

## 4. Filter

`showColumnFilters` default is **`false`**. When true, each `filterable` column gets a field.

```dart
enum PlexDataGridFilterMatch {
  contains,   // default
  equals,
  startsWith,
  greaterThan,
  lessThan,
}

const PlexDataGridColumnFilter({
  required this.columnId,
  required this.query,
  this.match = PlexDataGridFilterMatch.contains,
});
```

Toolbar search uses `showSearch` (default `true`) and `onSearch`.

## 5. Grouping and summaries

| Field | Default |
| --- | --- |
| `enableGrouping` | **`true`** |
| `groupByColumnId` | `null` — convenience for one id |
| `groupByColumnIds` | `null` — nest order, first is outer |
| `autoExpandGroups` | `true` |
| `showGroupSummaries` | **`true`** |
| `groupCaption` | `"key (count)"` |
| `onGroupChanged` | `null` — `ValueChanged<List<String>>` (empty = no grouping) |
| `groupSummary` | `null` — default count + numeric sums |
| `groupSummaryBuilder` | `null` — custom widget if summary is null |

```dart
PlexDataGrid<OrderRow>(
  columns: columns,
  rows: rows,
  enableGrouping: true,
  groupByColumnId: 'customer',
  showGroupSummaries: true,
  groupSummary: (group) => [
    PlexDataGridSummaryCell(
      columnId: 'customer',
      text: '${group.rows.length} rows',
    ),
  ],
)
```

`PlexDataGridGroup`: `key`, `rows`, optional `columnId` / `value`, `depth` (0 = top), `children`.

## 6. Export defaults (CSV / Excel / PDF)

On **`PlexDataGrid`**:

| Param | Default |
| --- | --- |
| `enableCsvExport` | **`true`** |
| `enableExcelExport` | **`true`** |
| `enablePdfExport` | **`true`** |

Export uses `PlexPrinter` (`lib/plex_utils/plex_printer.dart`). Cell text comes from `value`, not custom `cell` widgets.

On **deprecated** `PlexAdvanceDataTable`: Excel and PDF default `true`, **CSV defaults `false`**.

## 7. Freeze

| Param | Default | Meaning |
| --- | --- | --- |
| `frozenColumnCount` | `0` | Leading data columns stay put; selection checkbox is always frozen when present |
| `frozenRowCount` | `0` | First N **current page** data rows stay visible |

Together they form a 2×2 freeze pane.

## 8. Edit

Set `PlexDataGridColumn.editable: true` and at least one of:

- `onCellEdited: (row, columnId, newValue) {}` — does **not** rewrite `rows` by itself
- `applyCellEdit: (row, columnId, newValue) => updatedRow` — updates an internal working copy
- `onRowsChanged` — full list after `applyCellEdit`

Custom `cell` widgets are not replaced by the editor.

## 9. Size modes

```dart
enum PlexDataGridColumnSizeMode {
  fixed,    // DEFAULT — width or 160
  auto,     // max(header uppercase, cell text) on current page
  header,   // header/title only
  cells,    // cell values on current page only
  fill,     // leftover width by flex
  lastFill, // this (or last such) column takes remainder
}

enum PlexDataGridRowSizeMode {
  fixed, // DEFAULT — 34 compact / 44 comfortable
  auto,  // wrap default text cells; at least density height
}
```

Grid defaults: `columnSizeMode = fixed`, `rowSizeMode = fixed`, `headerRowSizeMode = fixed`.

`PlexDataGridSizer` measures with `TextPainter`. Auto-fit samples **header + current page only** (after sort/filter/paging), not the full dataset. Custom `cell` widgets are measured via `value.toString()`.

```dart
PlexDataGrid<OrderRow>(
  columns: columns,
  rows: rows,
  columnSizeMode: PlexDataGridColumnSizeMode.auto,
  rowSizeMode: PlexDataGridRowSizeMode.auto,
  headerRowSizeMode: PlexDataGridRowSizeMode.auto,
)
```

Per-column override: `PlexDataGridColumn.sizeMode` / `rowSizeMode`.

## 10. Other grid defaults

| Param | Default |
| --- | --- |
| `selectionMode` | `PlexDataGridSelectionMode.none` (`none` / `single` / `multiple`) |
| `pageSize` | `25` |
| `pageSizeOptions` | `[10, 25, 50, 100]` |
| `loading` | `false` |
| `emptyTitle` | `'No rows to show'` |
| `emptyMessage` | `'Try clearing a filter or widening your search.'` |
| `showToolbar` / `showSearch` / `showDensityToggle` / `showFooter` | `true` |
| `density` | `null` → `PlexThemeData.density` |

## 11. Advance wrapper (deprecated)

```dart
@Deprecated('Use PlexDataGrid')
PlexAdvanceDataTable({
  required this.title,
  required this.columns,   // PlexDataTableHeaderCell
  required this.controller, // PlexWidgetController<List<List<PlexDataTableValueCell>>?>
  this.freezeColumns = 0,   // → frozenColumnCount
  this.freezeRows = 0,      // → frozenRowCount
  this.enableExcelExport = true,
  this.enablePdfExport = true,
  this.enableCsvExport = false, // unlike PlexDataGrid
  this.enableColumnGrouping = true,
  // ...
});
```

`WidthMode` → `PlexDataGridColumnSizeMode` (`PlexAdvanceDataTableAdapter.sizeModeFor`):

| `WidthMode` | `PlexDataGridColumnSizeMode` |
| --- | --- |
| `none` | `fixed` |
| `auto` | `auto` |
| `fill` | `fill` |
| `lastColumnFill` | `lastFill` |
| `fitByColumnName` | `header` |
| `fitByCellValue` | `cells` |

Rows are `List<PlexDataTableValueCell>` driven by `PlexWidgetController`.

Still on the Advance constructor but **not passed through** to `PlexDataGrid`: `headerBackground`, `headerTextStyle`, `alternateColor`, `enableCopy`, `cellEditingWidget`, `cellEditingSubmit`. They compile; they do not drive the new engine. Use `PlexDataGrid` edit/style APIs instead.

`CustomColumnSizer` is deprecated and unused.

## Gotchas

- Auto width/height uses the **current page**, not all rows.
- Export always uses `value`.
- Advance CSV default (`false`) is not the same as `PlexDataGrid` (`true`).
