# Plex tables

Prefer [`PlexDataGrid`](PlexDataGridGuide.md) for new screens. The widgets below remain for existing tables.

## Import

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_widgets/plex_data_table.dart';
import 'package:plex/plex_widgets/plex_data_table_paginated.dart';
import 'package:plex/plex_widgets/plex_adv_data_table.dart';
```

## Which table

| Widget | Use |
| --- | --- |
| `PlexDataGrid` | New typed tables. Guide: [`PlexDataGridGuide.md`](PlexDataGridGuide.md) |
| `PlexDataTable` | Existing simple Material tables |
| `PlexDataTableWithPages` | Existing paginated Material tables |
| `PlexAdvanceDataTable` | Existing Syncfusion table. Deprecated for new work |

## `PlexDataTable`

```dart
PlexDataTable(
  columns: [
    PlexDataCell.text('ID'),
    PlexDataCell.text('Name'),
  ],
  rows: [
    [PlexDataCell.text('1'), PlexDataCell.text('Ada')],
    [PlexDataCell.text('2'), PlexDataCell.text('Linus')],
  ],
  enableSearch: true,
  enablePrint: true,
)
```

`PlexDataCell.custom` supplies a widget. Search, copy, and print default to on. Excel export on this table still uses Syncfusion `PlexPrinter.printExcel`.

## `PlexDataTableWithPages`

Same cell model as `PlexDataTable`, plus `perPageRows` (default `10`).

```dart
PlexDataTableWithPages(
  columns: columns,
  rows: rows,
  perPageRows: 25,
)
```

## `PlexAdvanceDataTable`

Requires `title`, `columns` (`PlexDataTableHeaderCell`), and `controller` (`PlexWidgetController<List<List<PlexDataTableValueCell>>?>`). Supports freeze, grouping, Excel, and PDF through Syncfusion.

```dart
PlexAdvanceDataTable(
  title: 'Employees',
  columns: [
    PlexDataTableHeaderCell.text('Id', isNumber: true),
    PlexDataTableHeaderCell.text('Name'),
  ],
  controller: rowsController,
  enableExcelExport: true,
  enablePdfExport: true,
)
```

## Example app

Gallery: **Tables → PlexDataGrid** (`/tables/data-grid`), **PlexDataTable** (`/tables/data-table`), **PlexDataTableWithPages** (`/tables/paginated`). Legacy advance table: `/legacy/advance-table`.

## Gotchas

- DataGrid export reads column `value`, not a custom `cell`.
- `PlexDataTable` print/export needs a bounded layout like the other tables.
- Do not start new screens on `PlexAdvanceDataTable`.
