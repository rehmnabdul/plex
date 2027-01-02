import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_printer.dart';
import 'package:plex/plex_widgets/plex_data_grid.dart';

class _Person {
  const _Person({
    required this.id,
    required this.name,
    required this.age,
    this.dept = 'Eng',
    this.role = 'Staff',
  });

  final int id;
  final String name;
  final int age;
  final String dept;
  final String role;
}

const List<_Person> _people = <_Person>[
  _Person(id: 1, name: 'Bob', age: 30, dept: 'Eng', role: 'Dev'),
  _Person(id: 2, name: 'Alice', age: 20, dept: 'Eng', role: 'Dev'),
  _Person(id: 3, name: 'Carol', age: 25, dept: 'HR', role: 'Staff'),
];

final List<PlexDataGridColumn<_Person>> _columns =
    <PlexDataGridColumn<_Person>>[
      PlexDataGridColumn<_Person>(
        id: 'name',
        title: 'Name',
        value: (_Person row) => row.name,
      ),
      PlexDataGridColumn<_Person>(
        id: 'age',
        title: 'Age',
        numeric: true,
        value: (_Person row) => row.age,
      ),
    ];

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      extensions: <ThemeExtension<dynamic>>[PlexThemeData.fallback()],
    ),
    home: Scaffold(body: SizedBox(width: 900, height: 640, child: child)),
  );
}

PlexDataGrid<_Person> _grid({
  List<_Person> rows = _people,
  List<PlexDataGridColumn<_Person>>? columns,
  PlexDataGridSelectionMode selectionMode = PlexDataGridSelectionMode.none,
  ValueChanged<List<_Person>>? onSelectionChanged,
  ValueChanged<PlexDataGridSort?>? onSort,
  ValueChanged<String>? onSearch,
  int pageSize = 25,
  bool loading = false,
  bool showSearch = true,
  bool showColumnFilters = false,
  // Explicit false keeps a clean toolbar; constructor defaults are true.
  bool enableGrouping = false,
  String? groupByColumnId,
  List<String>? groupByColumnIds,
  bool autoExpandGroups = true,
  bool showGroupSummaries = true,
  PlexDataGridGroupSummary<_Person>? groupSummary,
  bool enableCsvExport = false,
  bool enableExcelExport = false,
  bool enablePdfExport = false,
  bool showFooter = true,
  int frozenColumnCount = 0,
  PlexDataGridColumnSizeMode columnSizeMode = PlexDataGridColumnSizeMode.fixed,
  PlexDataGridRowSizeMode rowSizeMode = PlexDataGridRowSizeMode.fixed,
  PlexDataGridRowSizeMode headerRowSizeMode = PlexDataGridRowSizeMode.fixed,
  PlexDataGridCellStyle? Function(_Person row)? rowStyle,
}) {
  return PlexDataGrid<_Person>(
    columns: columns ?? _columns,
    rows: rows,
    rowId: (_Person row) => row.id,
    selectionMode: selectionMode,
    onSelectionChanged: onSelectionChanged,
    onSort: onSort,
    onSearch: onSearch,
    pageSize: pageSize,
    loading: loading,
    showSearch: showSearch,
    showColumnFilters: showColumnFilters,
    enableGrouping: enableGrouping,
    groupByColumnId: groupByColumnId,
    groupByColumnIds: groupByColumnIds,
    autoExpandGroups: autoExpandGroups,
    showGroupSummaries: showGroupSummaries,
    groupSummary: groupSummary,
    enableCsvExport: enableCsvExport,
    enableExcelExport: enableExcelExport,
    enablePdfExport: enablePdfExport,
    showFooter: showFooter,
    frozenColumnCount: frozenColumnCount,
    columnSizeMode: columnSizeMode,
    rowSizeMode: rowSizeMode,
    headerRowSizeMode: headerRowSizeMode,
    rowStyle: rowStyle,
  );
}

Size _enclosingSizedBox(WidgetTester tester, Finder of) {
  return tester.getSize(
    find.ancestor(of: of, matching: find.byType(SizedBox)).first,
  );
}

void main() {
  test('density row and header heights follow the three Plex levels', () {
    final PlexDataGridSizer sizer = PlexDataGridSizer();
    expect(sizer.densityRowHeight(PlexDensity.standard), 44);
    expect(sizer.densityHeaderHeight(PlexDensity.standard), 44);
    expect(sizer.densityRowHeight(PlexDensity.comfortable), 40);
    expect(sizer.densityHeaderHeight(PlexDensity.comfortable), 41);
    expect(sizer.densityRowHeight(PlexDensity.compact), 34);
    expect(sizer.densityHeaderHeight(PlexDensity.compact), 38);
  });

  testWidgets('builds with rows and columns', (tester) async {
    await tester.pumpWidget(_wrap(_grid()));
    expect(find.byType(PlexDataGrid<_Person>), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Carol'), findsOneWidget);
    expect(find.text('NAME'), findsOneWidget);
    expect(find.text('AGE'), findsOneWidget);
  });

  testWidgets('sort toggles row order and calls onSort', (tester) async {
    PlexDataGridSort? lastSort;
    await tester.pumpWidget(
      _wrap(
        _grid(
          onSort: (PlexDataGridSort? sort) {
            lastSort = sort;
          },
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('Bob')).dy <
          tester.getTopLeft(find.text('Alice')).dy,
      isTrue,
    );

    await tester.tap(find.text('NAME'));
    await tester.pump();

    expect(lastSort?.columnId, 'name');
    expect(lastSort?.direction, PlexDataGridSortDirection.ascending);
    expect(
      tester.getTopLeft(find.text('Alice')).dy <
          tester.getTopLeft(find.text('Bob')).dy,
      isTrue,
    );

    await tester.tap(find.text('NAME'));
    await tester.pump();

    expect(lastSort?.direction, PlexDataGridSortDirection.descending);
    expect(
      tester.getTopLeft(find.text('Carol')).dy <
          tester.getTopLeft(find.text('Alice')).dy,
      isTrue,
    );
  });

  testWidgets('search hides unmatched rows and calls onSearch', (tester) async {
    String? query;
    await tester.pumpWidget(
      _wrap(
        _grid(
          onSearch: (String value) {
            query = value;
          },
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('plex-data-grid-search')),
      'Alice',
    );
    await tester.pump();

    expect(query, 'Alice');
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-1')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-3')),
      findsNothing,
    );
  });

  testWidgets('single selection keeps only one row', (tester) async {
    List<_Person> selected = <_Person>[];
    await tester.pumpWidget(
      _wrap(
        _grid(
          selectionMode: PlexDataGridSelectionMode.single,
          onSelectionChanged: (List<_Person> rows) => selected = rows,
        ),
      ),
    );

    await tester.tap(find.byType(Checkbox).at(0));
    await tester.pump();
    expect(selected.map((_Person p) => p.name), <String>['Bob']);

    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pump();
    expect(selected.map((_Person p) => p.name), <String>['Alice']);
    expect(selected, hasLength(1));
  });

  testWidgets('multiple selection keeps several rows', (tester) async {
    List<_Person> selected = <_Person>[];
    await tester.pumpWidget(
      _wrap(
        _grid(
          selectionMode: PlexDataGridSelectionMode.multiple,
          onSelectionChanged: (List<_Person> rows) => selected = rows,
        ),
      ),
    );

    // Index 0 is select-all; 1 and 2 are Bob and Alice.
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pump();
    await tester.tap(find.byType(Checkbox).at(2));
    await tester.pump();

    expect(selected.map((_Person p) => p.name).toList(), <String>[
      'Bob',
      'Alice',
    ]);
  });

  testWidgets('pagination next and previous change the visible page', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(_grid(pageSize: 1)));

    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Alice'), findsNothing);
    expect(find.text('Page 1 of 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pump();

    expect(find.text('Bob'), findsNothing);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Page 2 of 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous page'));
    await tester.pump();

    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Page 1 of 3'), findsOneWidget);
  });

  testWidgets('empty state shows title when there are no rows', (tester) async {
    await tester.pumpWidget(_wrap(_grid(rows: const <_Person>[])));
    expect(find.byKey(const Key('plex-data-grid-empty')), findsOneWidget);
    expect(find.text('No rows to show'), findsOneWidget);
    expect(find.text('Bob'), findsNothing);
  });

  testWidgets('loading shows a progress bar', (tester) async {
    await tester.pumpWidget(_wrap(_grid(loading: true)));
    expect(find.byKey(const Key('plex-data-grid-loading')), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
  });

  test('engine search, column filter, sort, csv, and grouping', () {
    final List<_Person> searched = PlexDataGridEngine.search(
      _people,
      _columns,
      'a',
    );
    expect(searched.map((_Person p) => p.name), <String>['Alice', 'Carol']);

    final List<_Person> filtered = PlexDataGridEngine.filter(
      _people,
      _columns,
      <String, PlexDataGridColumnFilter>{
        'name': const PlexDataGridColumnFilter(
          columnId: 'name',
          query: 'Alice',
          match: PlexDataGridFilterMatch.equals,
        ),
      },
    );
    expect(filtered.map((_Person p) => p.name), <String>['Alice']);

    final List<_Person> starts = PlexDataGridEngine.filter(
      _people,
      _columns,
      <String, PlexDataGridColumnFilter>{
        'name': const PlexDataGridColumnFilter(
          columnId: 'name',
          query: 'Al',
          match: PlexDataGridFilterMatch.startsWith,
        ),
      },
    );
    expect(starts.map((_Person p) => p.name), <String>['Alice']);

    final List<_Person> older = PlexDataGridEngine.filter(
      _people,
      _columns,
      <String, PlexDataGridColumnFilter>{
        'age': const PlexDataGridColumnFilter(
          columnId: 'age',
          query: '24',
          match: PlexDataGridFilterMatch.greaterThan,
        ),
      },
    );
    expect(older.map((_Person p) => p.name), <String>['Bob', 'Carol']);

    final List<_Person> younger = PlexDataGridEngine.filter(
      _people,
      _columns,
      <String, PlexDataGridColumnFilter>{
        'age': const PlexDataGridColumnFilter(
          columnId: 'age',
          query: '25',
          match: PlexDataGridFilterMatch.lessThan,
        ),
      },
    );
    expect(younger.map((_Person p) => p.name), <String>['Alice']);

    expect(
      PlexDataGridEngine.distinctValues(_people, _deptColumns.last),
      <String>['Eng', 'HR'],
    );

    final List<_Person> deptValues = PlexDataGridEngine.filter(
      _people,
      _deptColumns,
      <String, PlexDataGridColumnFilter>{
        'dept': const PlexDataGridColumnFilter(
          columnId: 'dept',
          query: '',
          filterByValues: true,
          selectedValues: <String>{'Eng'},
        ),
      },
    );
    expect(deptValues.map((_Person p) => p.name), <String>['Bob', 'Alice']);

    final List<_Person> searchedThenValued = PlexDataGridEngine.filter(
      PlexDataGridEngine.search(_people, _deptColumns, 'a'),
      _deptColumns,
      <String, PlexDataGridColumnFilter>{
        'dept': const PlexDataGridColumnFilter(
          columnId: 'dept',
          query: '',
          filterByValues: true,
          selectedValues: <String>{'Eng'},
        ),
      },
    );
    expect(searchedThenValued.map((_Person p) => p.name), <String>['Alice']);

    final List<_Person> conditionAndValues = PlexDataGridEngine.filter(
      _people,
      _deptColumns,
      <String, PlexDataGridColumnFilter>{
        'name': const PlexDataGridColumnFilter(
          columnId: 'name',
          query: 'a',
          match: PlexDataGridFilterMatch.contains,
        ),
        'dept': const PlexDataGridColumnFilter(
          columnId: 'dept',
          query: '',
          filterByValues: true,
          selectedValues: <String>{'HR'},
        ),
      },
    );
    expect(conditionAndValues.map((_Person p) => p.name), <String>['Carol']);

    final List<_Person> sameColumn = PlexDataGridEngine.filter(
      _people,
      _deptColumns,
      <String, PlexDataGridColumnFilter>{
        'name': const PlexDataGridColumnFilter(
          columnId: 'name',
          query: 'a',
          match: PlexDataGridFilterMatch.contains,
          filterByValues: true,
          selectedValues: <String>{'Alice'},
        ),
      },
    );
    expect(sameColumn.map((_Person p) => p.name), <String>['Alice']);

    final List<_Person> sorted = PlexDataGridEngine.sort(
      List<_Person>.from(_people),
      _columns,
      const PlexDataGridSort(
        columnId: 'name',
        direction: PlexDataGridSortDirection.ascending,
      ),
    );
    expect(sorted.map((_Person p) => p.name), <String>[
      'Alice',
      'Bob',
      'Carol',
    ]);

    final List<PlexDataGridGroup<_Person>> groups = PlexDataGridEngine.group(
      _people,
      _deptColumns.last,
    );
    expect(groups, hasLength(2));
    expect(groups.first.key, 'Eng');
    expect(groups.first.rows, hasLength(2));
    expect(groups.last.key, 'HR');
    expect(groups.last.rows, hasLength(1));

    final List<PlexDataGridLine<_Person>> collapsed =
        PlexDataGridEngine.flatten(
          groups,
          caption: (PlexDataGridGroup<_Person> g) =>
              PlexDataGridEngine.defaultGroupCaption(g.key, g.rows.length),
          isExpanded: (String key) => false,
        );
    expect(collapsed, hasLength(2));
    expect(collapsed.every((PlexDataGridLine<_Person> l) => l.isGroup), isTrue);
    expect(collapsed.first.groupCaption, 'Eng (2)');

    final List<PlexDataGridLine<_Person>> expanded = PlexDataGridEngine.flatten(
      groups,
      caption: (PlexDataGridGroup<_Person> g) =>
          PlexDataGridEngine.defaultGroupCaption(g.key, g.rows.length),
      isExpanded: (String key) => true,
    );
    expect(
      expanded.where((PlexDataGridLine<_Person> l) => !l.isGroup),
      hasLength(3),
    );

    final String csv = PlexDataGridEngine.csv(_columns, _people);
    expect(csv, contains('Name,Age'));
    expect(csv, contains('Bob'));
    expect(csv, contains('30'));
  });

  test('printer csv quotes commas and pdf/excel bytes look valid', () {
    final String csv = PlexPrinter.buildCsv(
      <dynamic>['Name', 'Note'],
      <List<dynamic>>[
        <dynamic>['Bob', 'hello, world'],
        <dynamic>['Alice', 'say "hi"'],
      ],
    );
    expect(csv, contains('"hello, world"'));
    expect(csv, contains('"say ""hi"""'));

    final List<int> pdf = PlexPrinter.buildTablePdf(
      'People',
      <dynamic>['Name', 'Age'],
      <List<dynamic>>[
        <dynamic>['Bob', 30],
      ],
    );
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');

    final List<int> xlsx = PlexPrinter.buildExcelBytes(
      'People',
      <dynamic>['Name', 'Age'],
      <List<dynamic>>[
        <dynamic>['Bob', 30],
      ],
    );
    expect(xlsx[0], 0x50);
    expect(xlsx[1], 0x4B);
  });

  testWidgets('column filter and search apply together', (tester) async {
    await tester.pumpWidget(_wrap(_grid(showColumnFilters: true)));
    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-name')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-text-name')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('plex-data-grid-column-filter-query-name')),
      'a',
    );
    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-ok-name')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-1')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-3')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('plex-data-grid-search')),
      'Carol',
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-2')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-3')),
      findsOneWidget,
    );
  });

  testWidgets('column filter text filters apply equals', (tester) async {
    await tester.pumpWidget(_wrap(_grid(showColumnFilters: true)));

    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-name')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-text-name')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contains'), findsWidgets);
    expect(find.text('Show rows where:'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-match-name')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Equals').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('plex-data-grid-column-filter-query-name')),
      'Al',
    );
    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-ok-name')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-1')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-2')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-3')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-name')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('plex-data-grid-column-filter-query-name')),
      'Alice',
    );
    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-ok-name')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-2')),
      findsOneWidget,
    );
  });

  testWidgets('column filter value search selects matching values', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(_grid(showColumnFilters: true, columns: _deptColumns)),
    );

    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-dept')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sort A to Z'), findsOneWidget);
    expect(find.text('Text Filters'), findsOneWidget);
    expect(find.text('Select All'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('plex-data-grid-column-filter-search-dept')),
      'En',
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('plex-data-grid-column-filter-value-dept-Eng')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('plex-data-grid-column-filter-value-dept-HR')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-3')),
      findsNothing,
    );

    await tester.enterText(
      find.byKey(const Key('plex-data-grid-column-filter-search-dept')),
      '',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-ok-dept')),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-name')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('plex-data-grid-column-filter-search-name')),
      'a',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-1')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-3')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('plex-data-grid-column-filter-value-name-Carol')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<Object>('plex-data-grid-row-3')),
      findsNothing,
    );
  });

  testWidgets('grouping collapses rows under group headers', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          columns: _deptColumns,
          enableGrouping: true,
          groupByColumnId: 'dept',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Eng (2)'), findsOneWidget);
    expect(find.text('HR (1)'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Carol'), findsOneWidget);

    await tester.tap(find.byKey(const Key('plex-data-grid-group-Eng')));
    await tester.pump();

    expect(find.text('Eng (2)'), findsOneWidget);
    expect(find.text('Bob'), findsNothing);
    expect(find.text('Alice'), findsNothing);
    expect(find.text('Carol'), findsOneWidget);
  });

  test('nested groupBy flattens outer then inner groups', () {
    final List<PlexDataGridGroup<_Person>> nested = PlexDataGridEngine.groupBy(
      _people,
      <PlexDataGridColumn<_Person>>[_nestedColumns[2], _nestedColumns[3]],
    );
    expect(nested, hasLength(2));
    expect(nested.first.key, 'Eng');
    expect(nested.first.columnId, 'dept');
    expect(nested.first.rows, hasLength(2));
    expect(nested.first.children, hasLength(1));
    expect(nested.first.children.first.key, 'Eng/role:Dev');
    expect(nested.first.children.first.value, 'Dev');
    expect(nested.first.children.first.rows, hasLength(2));
    expect(nested.last.children.first.value, 'Staff');

    final List<PlexDataGridLine<_Person>> lines = PlexDataGridEngine.flatten(
      nested,
      caption: (PlexDataGridGroup<_Person> g) =>
          PlexDataGridEngine.defaultGroupCaption(
            (g.value ?? g.key).toString(),
            g.rows.length,
          ),
      isExpanded: (String key) => true,
      showSummaries: true,
    );
    expect(
      lines.map((PlexDataGridLine<_Person> l) => l.isGroup).toList(),
      <bool>[
        true,
        true,
        false,
        false,
        false,
        false,
        true,
        true,
        false,
        false,
        false,
      ],
    );
    expect(lines[0].groupCaption, 'Eng (2)');
    expect(lines[1].groupCaption, 'Dev (2)');
    expect(lines[1].groupKey, 'Eng/role:Dev');
    expect(lines[2].isSummary, isFalse);
    expect(lines[4].isSummary, isTrue);
    expect(lines[5].isSummary, isTrue);
    expect(lines[5].groupKey, 'Eng');
  });

  test('default group summary counts rows and sums numeric columns', () {
    final List<PlexDataGridGroup<_Person>> groups = PlexDataGridEngine.group(
      _people,
      _deptColumns.last,
    );
    final List<PlexDataGridSummaryCell> eng =
        PlexDataGridEngine.defaultGroupSummary(groups.first, _deptColumns);
    expect(
      eng.map((PlexDataGridSummaryCell c) => '${c.columnId}:${c.text}'),
      containsAll(<String>['name:2 items', 'age:Sum 50']),
    );
  });

  testWidgets('nested grouping shows inner group headers', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          columns: _nestedColumns,
          enableGrouping: true,
          groupByColumnIds: const <String>['dept', 'role'],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Eng (2)'), findsOneWidget);
    expect(find.text('Dev (2)'), findsOneWidget);
    expect(find.text('HR (1)'), findsOneWidget);
    expect(find.text('Staff (1)'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(
      find.byKey(const Key('plex-data-grid-group-Eng/role:Dev')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('plex-data-grid-group-Eng')));
    await tester.pump();
    expect(find.text('Dev (2)'), findsNothing);
    expect(find.text('Bob'), findsNothing);
    expect(find.text('Carol'), findsOneWidget);
  });

  testWidgets(
    'group summaries are visible by default and hide from the toolbar',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          _grid(
            columns: _deptColumns,
            enableGrouping: true,
            groupByColumnId: 'dept',
          ),
        ),
      );
      await tester.pump();

      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('Sum 50'), findsOneWidget);
      expect(find.text('1 items'), findsOneWidget);
      expect(find.text('Sum 25'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('plex-data-grid-summaries-toggle')),
      );
      await tester.pump();

      expect(find.text('2 items'), findsNothing);
      expect(find.text('Sum 50'), findsNothing);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Eng (2)'), findsOneWidget);
    },
  );

  testWidgets('custom groupSummary receives leaf rows and replaces default', (
    tester,
  ) async {
    final List<PlexDataGridGroup<_Person>> captured =
        <PlexDataGridGroup<_Person>>[];
    await tester.pumpWidget(
      _wrap(
        _grid(
          columns: _deptColumns,
          enableGrouping: true,
          groupByColumnId: 'dept',
          groupSummary: (PlexDataGridGroup<_Person> group) {
            captured.add(group);
            return <PlexDataGridSummaryCell>[
              PlexDataGridSummaryCell(
                columnId: 'name',
                text: 'custom-${group.rows.length}',
              ),
            ];
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('custom-2'), findsOneWidget);
    expect(find.text('custom-1'), findsOneWidget);
    expect(find.text('2 items'), findsNothing);
    expect(captured, isNotEmpty);
    expect(captured.first.rows.map((_Person p) => p.name).toList(), <String>[
      'Bob',
      'Alice',
    ]);
  });

  testWidgets('export and grouping toolbars are on by default', (tester) async {
    await tester.pumpWidget(
      _wrap(
        PlexDataGrid<_Person>(
          columns: _columns,
          rows: _people,
          rowId: (_Person row) => row.id,
        ),
      ),
    );
    expect(find.byKey(const Key('plex-data-grid-csv')), findsOneWidget);
    expect(find.byKey(const Key('plex-data-grid-excel')), findsOneWidget);
    expect(find.byKey(const Key('plex-data-grid-pdf')), findsOneWidget);
    expect(find.byKey(const Key('plex-data-grid-group-by')), findsOneWidget);
  });

  testWidgets('column filters are on by default and can be disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PlexDataGrid<_Person>(
          columns: _columns,
          rows: _people,
          rowId: (_Person row) => row.id,
        ),
      ),
    );
    expect(
      find.byKey(const Key('plex-data-grid-column-filter-name')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('plex-data-grid-column-filter-age')),
      findsOneWidget,
    );

    await tester.pumpWidget(
      _wrap(
        PlexDataGrid<_Person>(
          columns: _columns,
          rows: _people,
          rowId: (_Person row) => row.id,
          showColumnFilters: false,
        ),
      ),
    );
    expect(
      find.byKey(const Key('plex-data-grid-column-filter-name')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('plex-data-grid-column-filter-age')),
      findsNothing,
    );
  });

  testWidgets('export buttons appear when flags are on', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          enableCsvExport: true,
          enableExcelExport: true,
          enablePdfExport: true,
        ),
      ),
    );
    expect(find.byKey(const Key('plex-data-grid-csv')), findsOneWidget);
    expect(find.byKey(const Key('plex-data-grid-excel')), findsOneWidget);
    expect(find.byKey(const Key('plex-data-grid-pdf')), findsOneWidget);
  });

  testWidgets('custom button in a column fires callback', (tester) async {
    int taps = 0;
    final List<PlexDataGridColumn<_Person>> columns =
        <PlexDataGridColumn<_Person>>[
          ..._columns,
          PlexDataGridColumn<_Person>(
            id: 'action',
            title: 'Action',
            value: (_Person row) => row.id,
            cell: (BuildContext context, _Person row) {
              return TextButton(
                onPressed: () => taps++,
                child: Text('Edit ${row.name}'),
              );
            },
          ),
        ];

    await tester.pumpWidget(_wrap(_grid(columns: columns)));
    await tester.tap(find.text('Edit Bob'));
    await tester.pump();
    expect(taps, 1);

    final List<List<dynamic>> matrix = PlexDataGridEngine.exportMatrix(
      columns,
      _people,
    );
    expect(matrix.first, <dynamic>['Bob', 30, 1]);
    expect(matrix.first.every((dynamic cell) => cell is! Widget), isTrue);

    final String csv = PlexDataGridEngine.csv(columns, _people);
    expect(csv, contains('Bob,30,1'));
    expect(csv, isNot(contains('Edit Bob')));
  });

  testWidgets('rowStyle applies to default text cells', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          rowStyle: (_Person row) => row.name == 'Bob'
              ? const PlexDataGridCellStyle(color: Colors.red)
              : null,
        ),
      ),
    );

    expect(tester.widget<Text>(find.text('Bob')).style?.color, Colors.red);
    expect(
      tester.widget<Text>(find.text('Alice')).style?.color,
      isNot(Colors.red),
    );
    expect(
      tester.widget<Text>(find.text('Carol')).style?.color,
      isNot(Colors.red),
    );
  });

  testWidgets('cellStyle overrides rowStyle for that column', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          rowStyle: (_Person row) => row.name == 'Bob'
              ? const PlexDataGridCellStyle(color: Colors.blue)
              : null,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'name',
              title: 'Name',
              value: (_Person row) => row.name,
              cellStyle: (_Person row) => row.name == 'Bob'
                  ? const PlexDataGridCellStyle(color: Colors.green)
                  : null,
            ),
            PlexDataGridColumn<_Person>(
              id: 'age',
              title: 'Age',
              numeric: true,
              value: (_Person row) => row.age,
            ),
          ],
        ),
      ),
    );

    expect(tester.widget<Text>(find.text('Bob')).style?.color, Colors.green);
    expect(tester.widget<Text>(find.text('30')).style?.color, Colors.blue);
  });

  testWidgets('condition: negative numbers red', (tester) async {
    const List<_Person> rows = <_Person>[
      _Person(id: 10, name: 'Pos', age: 5),
      _Person(id: 11, name: 'Neg', age: -7),
    ];
    await tester.pumpWidget(
      _wrap(
        _grid(
          rows: rows,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'name',
              title: 'Name',
              value: (_Person row) => row.name,
            ),
            PlexDataGridColumn<_Person>(
              id: 'age',
              title: 'Age',
              numeric: true,
              value: (_Person row) => row.age,
              cellStyle: (_Person row) => row.age < 0
                  ? const PlexDataGridCellStyle(color: Colors.red, fontSize: 18)
                  : null,
            ),
          ],
        ),
      ),
    );

    final Text negative = tester.widget<Text>(find.text('-7'));
    expect(negative.style?.color, Colors.red);
    expect(negative.style?.fontSize, 18);

    final Text positive = tester.widget<Text>(find.text('5'));
    expect(positive.style?.color, isNot(Colors.red));
    expect(positive.style?.fontSize, isNot(18));
  });

  testWidgets('frozenColumnCount builds', (tester) async {
    await tester.pumpWidget(
      _wrap(
        PlexDataGrid<_Person>(
          columns: _columns,
          rows: _people,
          rowId: (_Person row) => row.id,
          frozenColumnCount: 1,
        ),
      ),
    );
    expect(find.byType(PlexDataGrid<_Person>), findsOneWidget);
    expect(find.text('Bob'), findsWidgets);
  });

  testWidgets('editable cell submits onCellEdited', (tester) async {
    String? edited;
    await tester.pumpWidget(
      _wrap(
        PlexDataGrid<_Person>(
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'name',
              title: 'Name',
              editable: true,
              value: (_Person row) => row.name,
            ),
          ],
          rows: _people,
          rowId: (_Person row) => row.id,
          onCellEdited: (_Person row, String columnId, String value) {
            edited = '$columnId:$value';
          },
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('plex-data-grid-edit-name-1')),
      'Robert',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(edited, 'name:Robert');
  });

  testWidgets('frozenRowCount builds', (tester) async {
    await tester.pumpWidget(
      _wrap(
        PlexDataGrid<_Person>(
          columns: _columns,
          rows: _people,
          rowId: (_Person row) => row.id,
          frozenRowCount: 1,
        ),
      ),
    );
    expect(find.byType(PlexDataGrid<_Person>), findsOneWidget);
    expect(find.text('Bob'), findsWidgets);
  });

  testWidgets('applyCellEdit mutates rows and fires onRowsChanged', (
    tester,
  ) async {
    final List<_MutablePerson> rows = <_MutablePerson>[
      _MutablePerson(id: 1, name: 'Bob', age: 30),
      _MutablePerson(id: 2, name: 'Alice', age: 20),
    ];
    List<_MutablePerson>? changed;

    await tester.pumpWidget(
      _wrap(
        PlexDataGrid<_MutablePerson>(
          columns: <PlexDataGridColumn<_MutablePerson>>[
            PlexDataGridColumn<_MutablePerson>(
              id: 'name',
              title: 'Name',
              editable: true,
              value: (_MutablePerson row) => row.name,
            ),
          ],
          rows: rows,
          rowId: (_MutablePerson row) => row.id,
          applyCellEdit: (_MutablePerson row, String columnId, String value) {
            row.name = value;
            return row;
          },
          onRowsChanged: (List<_MutablePerson> next) => changed = next,
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('plex-data-grid-edit-name-1')),
      'Robert',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(changed, isNotNull);
    expect(changed!.firstWhere((_MutablePerson p) => p.id == 1).name, 'Robert');
  });

  testWidgets('default constructors unchanged keep 160 column width', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'gridDefHdr',
              title: 'GridDefHdr',
              value: (_Person row) => row.name,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(PlexDataGrid<_Person>), findsOneWidget);
    expect(find.text('GRIDDEFHDR'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(_enclosingSizedBox(tester, find.text('GRIDDEFHDR')).width, 160);
    expect(_enclosingSizedBox(tester, find.text('Bob')).width, 160);
  });

  testWidgets('fixed width column is 80', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'fixed80',
              title: 'Fixed80',
              width: 80,
              sizeMode: PlexDataGridColumnSizeMode.fixed,
              value: (_Person row) => row.name,
            ),
          ],
        ),
      ),
    );

    expect(
      _enclosingSizedBox(tester, find.text('FIXED80')).width,
      closeTo(80, 1),
    );
    expect(_enclosingSizedBox(tester, find.text('Bob')).width, closeTo(80, 1));
  });

  testWidgets('auto width from long cell is wider than fixed', (tester) async {
    const String longCell = 'WWWWWWWWWWWWWWWWWWWW';
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'autoName',
              title: 'N',
              sizeMode: PlexDataGridColumnSizeMode.auto,
              value: (_Person row) => row.id == 1 ? longCell : row.name,
            ),
            PlexDataGridColumn<_Person>(
              id: 'fixed80',
              title: 'Fixed80',
              width: 80,
              sizeMode: PlexDataGridColumnSizeMode.fixed,
              value: (_Person row) => row.age,
            ),
          ],
        ),
      ),
    );

    final double autoWidth = _enclosingSizedBox(
      tester,
      find.text(longCell),
    ).width;
    final double fixedWidth = _enclosingSizedBox(
      tester,
      find.text('FIXED80'),
    ).width;
    expect(autoWidth, greaterThan(fixedWidth));
  });

  testWidgets('wrap height with fixed width exceeds density 44', (
    tester,
  ) async {
    const String wrapCell =
        'alpha bravo charlie delta echo foxtrot golf hotel india';
    const List<_Person> rows = <_Person>[
      _Person(id: 101, name: wrapCell, age: 1),
      _Person(id: 102, name: 'Hi', age: 2),
    ];
    await tester.pumpWidget(
      _wrap(
        _grid(
          rows: rows,
          showSearch: false,
          showFooter: false,
          rowSizeMode: PlexDataGridRowSizeMode.auto,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'wrapCol',
              title: 'WrapCol',
              width: 80,
              sizeMode: PlexDataGridColumnSizeMode.fixed,
              rowSizeMode: PlexDataGridRowSizeMode.auto,
              value: (_Person row) => row.name,
            ),
          ],
        ),
      ),
    );

    final double wrapHeight = tester
        .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-101')))
        .height;
    final double shortHeight = tester
        .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-102')))
        .height;
    expect(wrapHeight, greaterThan(44));
    expect(wrapHeight, greaterThan(shortHeight));
  });

  testWidgets('fill flex shares space with flex 2 wider', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'fillOne',
              title: 'FillOne',
              sizeMode: PlexDataGridColumnSizeMode.fill,
              flex: 1,
              value: (_Person row) => row.name,
            ),
            PlexDataGridColumn<_Person>(
              id: 'fillTwo',
              title: 'FillTwo',
              sizeMode: PlexDataGridColumnSizeMode.fill,
              flex: 2,
              value: (_Person row) => row.age,
            ),
          ],
        ),
      ),
    );

    final double flex1 = _enclosingSizedBox(tester, find.text('FILLONE')).width;
    final double flex2 = _enclosingSizedBox(tester, find.text('FILLTWO')).width;
    expect(flex1, greaterThan(160));
    expect(flex2, greaterThan(160));
    expect(flex2, greaterThan(flex1));
  });

  testWidgets('freeze plus auto still shows long cell', (tester) async {
    const String frozenLong = 'FROZEN_AUTO_WWWWWWWWWWWWWWWWWWWW';
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          frozenColumnCount: 1,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'frozenAuto',
              title: 'FzAuto',
              sizeMode: PlexDataGridColumnSizeMode.auto,
              value: (_Person row) => row.id == 1 ? frozenLong : row.name,
            ),
            PlexDataGridColumn<_Person>(
              id: 'shortFixed',
              title: 'Short80',
              width: 80,
              sizeMode: PlexDataGridColumnSizeMode.fixed,
              value: (_Person row) => row.age,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(PlexDataGrid<_Person>), findsOneWidget);
    expect(find.text(frozenLong), findsWidgets);
    final double autoWidth = _enclosingSizedBox(
      tester,
      find.text(frozenLong).first,
    ).width;
    final double fixedWidth = _enclosingSizedBox(
      tester,
      find.text('SHORT80').first,
    ).width;
    expect(autoWidth, greaterThan(fixedWidth));
  });

  testWidgets(
    'horizontal drag does not throw Scrollbar PrimaryScrollController',
    (tester) async {
      final List<PlexDataGridColumn<_Person>> wideColumns =
          <PlexDataGridColumn<_Person>>[
            for (int i = 0; i < 8; i++)
              PlexDataGridColumn<_Person>(
                id: 'c$i',
                title: 'Col$i',
                width: 180,
                value: (_Person row) => '${row.name}-$i',
              ),
          ];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            platform: TargetPlatform.windows,
            useMaterial3: true,
            extensions: <ThemeExtension<dynamic>>[PlexThemeData.fallback()],
          ),
          home: Scaffold(
            body: SizedBox(
              width: 900,
              height: 640,
              child: _grid(columns: wideColumns, frozenColumnCount: 0),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Bob-0'), const Offset(-240, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('auto header with chrome wraps and grows above density', (
    tester,
  ) async {
    const String longTitle = 'Very Long Header Title For Wrap';
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          showColumnFilters: true,
          enableGrouping: true,
          headerRowSizeMode: PlexDataGridRowSizeMode.auto,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'longHdr',
              title: longTitle,
              width: 120,
              sizeMode: PlexDataGridColumnSizeMode.fixed,
              value: (_Person row) => row.name,
            ),
          ],
        ),
      ),
    );

    final double headerHeight = tester
        .getSize(find.byKey(const Key('plex-data-grid-header')))
        .height;
    expect(headerHeight, greaterThan(44));
    expect(find.text(longTitle.toUpperCase()), findsOneWidget);
    expect(
      tester.getSize(find.text(longTitle.toUpperCase())).height,
      lessThanOrEqualTo(headerHeight),
    );
  });

  testWidgets('auto column width grows when filter button is shown', (
    tester,
  ) async {
    Future<double> pumpAutoWidth({required bool showColumnFilters}) async {
      await tester.pumpWidget(
        _wrap(
          _grid(
            showSearch: false,
            showFooter: false,
            showColumnFilters: showColumnFilters,
            enableGrouping: false,
            columns: <PlexDataGridColumn<_Person>>[
              PlexDataGridColumn<_Person>(
                id: 'autoHdr',
                title: 'AutoHeader',
                sizeMode: PlexDataGridColumnSizeMode.auto,
                value: (_Person row) => row.name,
              ),
            ],
          ),
        ),
      );
      return _enclosingSizedBox(tester, find.text('AUTOHEADER')).width;
    }

    final double withoutFilter = await pumpAutoWidth(showColumnFilters: false);
    final double withFilter = await pumpAutoWidth(showColumnFilters: true);
    expect(withFilter, greaterThan(withoutFilter));
    expect(
      withFilter - withoutFilter,
      closeTo(PlexDataGridSizer.filterIconExtra, 1),
    );
  });

  testWidgets('custom cell taller than density grows auto row', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          rowSizeMode: PlexDataGridRowSizeMode.auto,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'customTall',
              title: 'Custom',
              width: 120,
              value: (_Person row) => row.name,
              cell: (BuildContext context, _Person row) {
                if (row.id == 1) {
                  return const SizedBox(height: 72, child: Text('Tall custom'));
                }
                return Text(row.name);
              },
            ),
          ],
        ),
      ),
    );

    final double tallHeight = tester
        .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-1')))
        .height;
    final double shortHeight = tester
        .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-2')))
        .height;
    expect(tallHeight, greaterThanOrEqualTo(72));
    expect(tallHeight, greaterThan(shortHeight));
    expect(find.text('Tall custom'), findsOneWidget);
  });

  testWidgets('auto row measures Material custom cells without ancestor errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          rowSizeMode: PlexDataGridRowSizeMode.auto,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'materialCells',
              title: 'Material',
              width: 220,
              value: (_Person row) => row.name,
              cell: (BuildContext context, _Person row) {
                if (row.id != 1) {
                  return Text(row.name);
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Chip(label: Text('Ready')),
                    IconButton(
                      tooltip: 'Info',
                      onPressed: () {},
                      icon: const Icon(Icons.info_outline),
                    ),
                    const Tooltip(
                      message: 'Defects',
                      child: Icon(Icons.visibility_outlined, size: 18),
                    ),
                    PopupMenuButton<String>(
                      itemBuilder: (BuildContext context) {
                        return const <PopupMenuEntry<String>>[
                          PopupMenuItem<String>(value: 'a', child: Text('A')),
                        ];
                      },
                    ),
                    const SizedBox(height: 72, child: Text('Tall material')),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final double tallHeight = tester
        .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-1')))
        .height;
    final double shortHeight = tester
        .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-2')))
        .height;
    expect(tallHeight, greaterThan(44));
    expect(tallHeight, greaterThanOrEqualTo(72));
    expect(tallHeight, greaterThan(shortHeight));
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Tall material'), findsOneWidget);
    expect(find.byType(Chip), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsOneWidget);
  });

  testWidgets('freeze plus auto keeps matching row heights', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          frozenColumnCount: 1,
          rowSizeMode: PlexDataGridRowSizeMode.auto,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'frozenName',
              title: 'Name',
              width: 100,
              value: (_Person row) => row.name,
            ),
            PlexDataGridColumn<_Person>(
              id: 'scrollCustom',
              title: 'Custom',
              width: 120,
              value: (_Person row) => row.age,
              cell: (BuildContext context, _Person row) {
                if (row.id == 1) {
                  return const SizedBox(height: 72, child: Text('Frozen tall'));
                }
                return Text('${row.age}');
              },
            ),
          ],
        ),
      ),
    );

    final double frozenHeight = tester
        .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-f-1')))
        .height;
    final double scrollHeight = tester
        .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-1')))
        .height;
    expect(frozenHeight, greaterThanOrEqualTo(72));
    expect(scrollHeight, frozenHeight);
  });

  testWidgets('text scale above 1 increases auto wrap height', (tester) async {
    const String wrapCell =
        'alpha bravo charlie delta echo foxtrot golf hotel india';
    const List<_Person> rows = <_Person>[
      _Person(id: 101, name: wrapCell, age: 1),
    ];

    Future<double> pumpScaled(double scale) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            extensions: <ThemeExtension<dynamic>>[PlexThemeData.fallback()],
          ),
          builder: (BuildContext context, Widget? child) {
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            );
          },
          home: Scaffold(
            body: SizedBox(
              width: 900,
              height: 640,
              child: _grid(
                rows: rows,
                showSearch: false,
                showFooter: false,
                rowSizeMode: PlexDataGridRowSizeMode.auto,
                columns: <PlexDataGridColumn<_Person>>[
                  PlexDataGridColumn<_Person>(
                    id: 'wrapScale',
                    title: 'WrapScale',
                    width: 80,
                    sizeMode: PlexDataGridColumnSizeMode.fixed,
                    value: (_Person row) => row.name,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      return tester
          .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-101')))
          .height;
    }

    final double unscaled = await pumpScaled(1);
    final double scaled = await pumpScaled(2);
    expect(scaled, greaterThan(unscaled));
  });

  testWidgets('fixed row size mode keeps density height', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _grid(
          showSearch: false,
          showFooter: false,
          columns: <PlexDataGridColumn<_Person>>[
            PlexDataGridColumn<_Person>(
              id: 'fixedRow',
              title: 'FixedRow',
              width: 80,
              value: (_Person row) =>
                  'alpha bravo charlie delta echo foxtrot golf',
            ),
          ],
        ),
      ),
    );

    expect(
      tester
          .getSize(find.byKey(const ValueKey<Object>('plex-data-grid-row-1')))
          .height,
      44,
    );
  });
}

class _MutablePerson {
  _MutablePerson({required this.id, required this.name, required this.age});

  final int id;
  String name;
  final int age;
}

final List<PlexDataGridColumn<_Person>> _deptColumns =
    <PlexDataGridColumn<_Person>>[
      ..._columns,
      PlexDataGridColumn<_Person>(
        id: 'dept',
        title: 'Dept',
        value: (_Person row) => row.dept,
      ),
    ];

final List<PlexDataGridColumn<_Person>> _nestedColumns =
    <PlexDataGridColumn<_Person>>[
      ..._deptColumns,
      PlexDataGridColumn<_Person>(
        id: 'role',
        title: 'Role',
        value: (_Person row) => row.role,
      ),
    ];
