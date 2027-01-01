# PlexDataGrid

`PlexDataGrid<T>` is the recommended table for new Plex screens. It is a typed, first-party grid: sort, search, column filters, grouping, summaries, freeze panes, in-place edit, size modes, and CSV / Excel / PDF export.

Older tables stay available: `PlexDataTable`, `PlexDataTableWithPages`, and `PlexAdvanceDataTable`. Prefer `PlexDataGrid` for new work.

## Import

On Plex 1.0.6 and later, app UI code uses `package:material_ui`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_widgets/plex_data_grid.dart';
```

`PlexDataGrid` does not use Syncfusion.

## Minimal grid

Required: `columns` and `rows`. `pageSize` must be greater than 0 (default `25`).

```dart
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

Give the grid a bounded height. If the parent is unbounded (for example a `Column` inside a scroll view), set `height`. A dashboard body that already has a max height can omit `height` and the grid fills that space.

```dart
SingleChildScrollView(
  child: Column(
    children: [
      PlexDataGrid<OrderRow>(
        height: 560,
        columns: columns,
        rows: rows,
      ),
    ],
  ),
)
```

## Columns

`PlexDataGridColumn<T>` required fields: `id`, `title`, `value`.

| Field | Default | Notes |
| --- | --- | --- |
| `value` | required | `Object? Function(T row)` — sort, search, filter, CSV/Excel/PDF |
| `cell` | `null` | Custom widget. Does not replace `value` for export. Auto row height layout-measures this widget |
| `cellStyle` | `null` | Styles the default text cell |
| `sortable` / `searchable` / `filterable` / `groupable` | `true` | |
| `numeric` | `false` | Right-aligns and uses tabular figures |
| `width` | `null` → 160 when mode is `fixed` | |
| `sizeMode` | `null` → grid `columnSizeMode` | |
| `minWidth` / `maxWidth` | unset auto-fit ~48 / ~480 | |
| `flex` | `1` | Share for `fill` |
| `rowSizeMode` | `null` → grid `rowSizeMode` | |
| `editable` | `false` | Default text cells only |

### Custom cell and style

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

`PlexDataGridCellStyle` fields: `color`, `backgroundColor`, `fontSize`, `fontWeight`, `textAlign`. `merge` lets a cell style overlay `PlexDataGrid.rowStyle`.

Export always reads `value`, not the custom `cell` widget.

## Toolbar

| Param | Default |
| --- | --- |
| `title` / `subtitle` | optional |
| `showToolbar` | `true` |
| `showSearch` | `true` |
| `showDensityToggle` | `true` |
| `enableGrouping` | `true` |
| `enableCsvExport` / `enableExcelExport` / `enablePdfExport` | `true` |
| `actions` | extra widgets on the toolbar |

```dart
PlexDataGrid<OrderRow>(
  title: 'Orders',
  actions: IconButton(
    icon: const Icon(Icons.refresh),
    onPressed: reload,
  ),
  columns: columns,
  rows: rows,
)
```

Set `showToolbar: false` to hide the whole bar.

## Sort, search, filters

Header tap cycles ascending → descending → unsorted. Listen with:

```dart
onSort: (PlexDataGridSort? sort) {},
onSearch: (String query) {},
```

Toolbar search uses `showSearch` (default `true`).

`showColumnFilters` default is **`true`**. Each `filterable` column gets a filter button on the header. Set `showColumnFilters: false` to hide those buttons. The popup combines sort, text filters, and distinct-value search.

**Text Filters** expand to **Show rows where**. Each condition uses a match mode and a query. Two conditions combine with And / Or. Match modes:

```dart
enum PlexDataGridFilterMatch {
  contains,   // default
  equals,
  startsWith,
  greaterThan,
  lessThan,
}
```

**Value search** lists that column’s distinct values with Select All. Typing in Search keeps only matching values, selects those matches, and hides every other row immediately. You can then uncheck some of the matching values. Distinct values come from rows that already pass toolbar search and the other column filters. Empty or null cells appear as `(Blanks)`.

Text conditions and selected values apply together on the same column. **OK** keeps the popup choices. **Cancel** restores the filter from when the popup opened. **Clear Filter** removes that column’s filter. Filters on different columns still apply together.

## Selection and row identity

```dart
selectionMode: PlexDataGridSelectionMode.multiple, // none | single | multiple
onSelectionChanged: (List<OrderRow> selected) {},
onRowTap: (OrderRow row) {},
rowId: (OrderRow row) => row.id,
```

`rowId` should be stable. If omitted, the grid uses `identityHashCode`.

## Paging

| Param | Default |
| --- | --- |
| `pageSize` | `25` |
| `pageSizeOptions` | `[10, 25, 50, 100]` |
| `showFooter` | `true` |
| `loading` | `false` |
| `emptyTitle` | `'No rows to show'` |
| `emptyMessage` | `'Try clearing a filter or widening your search.'` |

## Grouping and summaries

```dart
PlexDataGrid<OrderRow>(
  columns: columns,
  rows: rows,
  enableGrouping: true,
  groupByColumnIds: const ['customer'],
  showGroupSummaries: true,
  groupSummary: (group) => [
    PlexDataGridSummaryCell(
      columnId: 'customer',
      text: '${group.rows.length} rows',
    ),
  ],
)
```

| Field | Default |
| --- | --- |
| `enableGrouping` | `true` |
| `groupByColumnId` | convenience for one id |
| `groupByColumnIds` | nest order, first is outer |
| `autoExpandGroups` | `true` |
| `showGroupSummaries` | `true` |
| `groupCaption` | `"key (count)"` |
| `onGroupChanged` | `ValueChanged<List<String>>` |
| `groupSummary` | default count + numeric sums |
| `groupSummaryBuilder` | custom widget if summary is null |

`PlexDataGridGroup`: `key`, `rows` (all descendant leaf rows), optional `columnId` / `value`, `depth` (0 = top), `children`.

## Freeze

| Param | Default | Meaning |
| --- | --- | --- |
| `frozenColumnCount` | `0` | Leading data columns stay put. The selection checkbox is always frozen when present |
| `frozenRowCount` | `0` | First N **current page** data rows stay visible |

Together they form a 2×2 freeze pane.

```dart
PlexDataGrid<OrderRow>(
  columns: columns,
  rows: rows,
  frozenColumnCount: 1,
  frozenRowCount: 1,
)
```

## Edit

Set `PlexDataGridColumn.editable: true` and at least one of:

- `onCellEdited: (row, columnId, newValue) {}` — does **not** rewrite `rows` by itself
- `applyCellEdit: (row, columnId, newValue) => updatedRow` — updates an internal working copy
- `onRowsChanged` — full list after `applyCellEdit`

```dart
PlexDataGrid<OrderRow>(
  columns: [
    PlexDataGridColumn<OrderRow>(
      id: 'customer',
      title: 'Customer',
      editable: true,
      value: (row) => row.customer,
    ),
  ],
  rows: rows,
  applyCellEdit: (row, columnId, newValue) {
    if (columnId == 'customer') {
      return OrderRow(row.id, newValue, row.total);
    }
    return row;
  },
  onRowsChanged: (updated) => setState(() => rows = updated),
)
```

Custom `cell` widgets are not replaced by the editor.

## Size modes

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
  fixed, // DEFAULT — 34 compact / 40 comfortable / 44 standard
  auto,  // wrap and grow to the tallest cell; at least density height
}
```

Grid defaults: `columnSizeMode = fixed`, `rowSizeMode = fixed`, `headerRowSizeMode = fixed`.

Auto-fit samples **header + current page only** (after sort/filter/paging), not the full dataset. Header auto width and wrap height include sort, filter, and group buttons. Default text uses `TextPainter` with the ambient text scale. Custom `cell` widgets are layout-measured at the resolved column width. Set `rowSizeMode` and `headerRowSizeMode` to `auto` when titles or cells should wrap instead of ellipsizing.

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

`density` overrides `PlexThemeData.density` for this grid (`compact` / `comfortable`).

## Export

On **`PlexDataGrid`**:

| Param | Default |
| --- | --- |
| `enableCsvExport` | `true` |
| `enableExcelExport` | `true` |
| `enablePdfExport` | `true` |

Export uses `PlexPrinter`. Cell text comes from `value`.

- CSV: `PlexPrinter.printCsv`
- PDF: `PlexPrinter.printPdf`
- Excel: `PlexPrinter.buildExcelBytes` + `saveExcelFile` (Plex OOXML, no Syncfusion)

`PlexDataTable` and `PlexDataTableWithPages` still call Syncfusion `PlexPrinter.printExcel`. `PlexAdvanceDataTable` still uses Syncfusion DataGrid export.

## Other tables

| Widget | Use |
| --- | --- |
| `PlexDataGrid` | New typed tables |
| `PlexDataTable` | Existing simple tables |
| `PlexDataTableWithPages` | Existing paginated tables |
| `PlexAdvanceDataTable` | Existing Syncfusion advance table (`PlexDataTableHeaderCell` / `PlexDataTableValueCell`) |

## Example app

See [`example/lib/pages/tables/table_pages.dart`](../../example/lib/pages/tables/table_pages.dart). Dashboard route: **Tables → PlexDataGrid** (`/tables/data-grid`).

## Gotchas

- Auto width/height uses the **current page**, not all rows.
- Export always uses `value`.
- `pageSize` must be `> 0`.
- Apps on 1.0.6+ should import `package:material_ui/material_ui.dart`. Flutter `ThemeData` and `material_ui` `ThemeData` are distinct types.
- `PlexTheme.getThemeByBrightness` attaches `PlexThemeData` so the grid follows the app seed and brightness. A custom `PlexTheme.appTheme` also receives that extension.
