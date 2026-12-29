import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widgets/plex_data_grid.dart';
import 'package:plex/plex_widgets/plex_data_table.dart';
import 'package:plex/plex_widgets/plex_data_table_paginated.dart';
import 'package:plex_app/data/gallery_sample_data.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class DataGridPage extends StatelessWidget {
  const DataGridPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return GalleryPage(
      title: 'PlexDataGrid',
      description: 'Typed grid with search, filters, grouping, freeze, edit, and export.',
      group: 'Tables',
      children: <Widget>[
        DemoSection(
          title: 'Employees',
          child: SizedBox(
            height: 560,
            child: PlexDataGrid<GalleryEmployee>(
              title: 'Employees',
              subtitle: 'Freeze, group, filter, and export',
              height: 540,
              frozenColumnCount: 1,
              selectionMode: PlexDataGridSelectionMode.multiple,
              pageSize: 10,
              rowId: (GalleryEmployee row) => row.id,
              showColumnFilters: true,
              enableGrouping: true,
              groupByColumnIds: const <String>['role', 'status'],
              enableCsvExport: true,
              enableExcelExport: true,
              enablePdfExport: true,
              rows: galleryEmployees,
              columns: <PlexDataGridColumn<GalleryEmployee>>[
                PlexDataGridColumn<GalleryEmployee>(
                  id: 'id',
                  title: 'Id',
                  numeric: true,
                  width: 80,
                  value: (GalleryEmployee row) => row.id,
                ),
                PlexDataGridColumn<GalleryEmployee>(
                  id: 'name',
                  title: 'Name',
                  value: (GalleryEmployee row) => row.fullName,
                ),
                PlexDataGridColumn<GalleryEmployee>(
                  id: 'role',
                  title: 'Role',
                  value: (GalleryEmployee row) => row.role,
                ),
                PlexDataGridColumn<GalleryEmployee>(
                  id: 'grade',
                  title: 'Grade',
                  numeric: true,
                  width: 90,
                  value: (GalleryEmployee row) => row.grade,
                  cellStyle: (GalleryEmployee row) => row.grade >= 16
                      ? PlexDataGridCellStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.statusSuccess,
                        )
                      : null,
                ),
                PlexDataGridColumn<GalleryEmployee>(
                  id: 'status',
                  title: 'Status',
                  width: 120,
                  value: (GalleryEmployee row) => row.status,
                  cellStyle: (GalleryEmployee row) {
                    if (row.status == 'On leave') {
                      return PlexDataGridCellStyle(color: colors.statusWarning);
                    }
                    if (row.status == 'Contract') {
                      return PlexDataGridCellStyle(color: colors.statusInfo);
                    }
                    return null;
                  },
                ),
                PlexDataGridColumn<GalleryEmployee>(
                  id: 'delta',
                  title: 'Delta',
                  numeric: true,
                  width: 90,
                  value: (GalleryEmployee row) => row.delta,
                  cellStyle: (GalleryEmployee row) => row.delta < 0
                      ? PlexDataGridCellStyle(color: colors.statusDanger)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DataTablePage extends StatefulWidget {
  const DataTablePage({super.key});

  @override
  State<DataTablePage> createState() => _DataTablePageState();
}

class _DataTablePageState extends State<DataTablePage> {
  List<List<PlexDataCell>>? _rows;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _rows = null);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      _rows = galleryOrders
          .map(
            (GalleryOrder order) => <PlexDataCell>[
              PlexDataCell.text(order.id),
              PlexDataCell.text(order.customer),
              PlexDataCell.text(
                order.total.toStringAsFixed(2),
                numberField: true,
              ),
              PlexDataCell.text(order.status),
            ],
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexDataTable',
      description:
          'Legacy Material table with search, print, copy, and shimmer.',
      group: 'Tables',
      children: <Widget>[
        DemoSection(
          title: 'Orders',
          child: SizedBox(
            height: 480,
            child: PlexDataTable(
              columns: <PlexDataCell>[
                PlexDataCell.text('Order'),
                PlexDataCell.text('Customer'),
                PlexDataCell.text('Total'),
                PlexDataCell.text('Status'),
              ],
              rows: _rows,
              enableSearch: true,
              enablePrint: true,
              onRefresh: _load,
            ),
          ),
        ),
      ],
    );
  }
}

class PaginatedTablePage extends StatelessWidget {
  const PaginatedTablePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexDataTableWithPages',
      description: 'Paginated wrapper around the legacy data table.',
      group: 'Tables',
      children: <Widget>[
        DemoSection(
          title: 'Paged orders',
          child: SizedBox(
            height: 480,
            child: PlexDataTableWithPages(
              perPageRows: 8,
              columns: <PlexDataCell>[
                PlexDataCell.text('Order'),
                PlexDataCell.text('Customer'),
                PlexDataCell.text('Total'),
                PlexDataCell.text('Status'),
              ],
              rows: galleryOrders
                  .map(
                    (GalleryOrder order) => <PlexDataCell>[
                      PlexDataCell.text(order.id),
                      PlexDataCell.text(order.customer),
                      PlexDataCell.text(
                        order.total.toStringAsFixed(2),
                        numberField: true,
                      ),
                      PlexDataCell.text(order.status),
                    ],
                  )
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: PlexDim.small),
      ],
    );
  }
}
