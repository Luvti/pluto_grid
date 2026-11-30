import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';
import 'package:pluto_grid_plus/src/ui/ui.dart';

/// A cell that counts how often its state is created, so a test can tell a
/// moved row from a rebuilt one.
class _CountingCell extends StatefulWidget {
  const _CountingCell({required this.text});

  final String text;

  static int created = 0;

  @override
  State<_CountingCell> createState() => _CountingCellState();
}

class _CountingCellState extends State<_CountingCell> {
  @override
  void initState() {
    super.initState();
    _CountingCell.created++;
  }

  @override
  Widget build(BuildContext context) => Text(widget.text);
}

/// Row keys whose text is the same, as two `UniqueKey`s whose 5-digit hash
/// matches. They still compare by identity.
class _SameTextKey extends LocalKey {
  const _SameTextKey(this.id);

  final int id;

  @override
  String toString() => '[#00000]';
}

void main() {
  const String nameField = 'name';
  const String orderField = 'order';
  const int rowCount = 8;

  late PlutoGridStateManager stateManager;
  late List<PlutoColumn> columns;

  Future<void> buildGrid(
    WidgetTester tester, {
    Key Function(int index)? rowKey,
  }) async {
    columns = <PlutoColumn>[
      PlutoColumn(
        title: nameField,
        field: nameField,
        type: PlutoColumnType.text(),
        renderer: (PlutoColumnRendererContext context) =>
            _CountingCell(text: context.cell.value.toString()),
      ),
      PlutoColumn(
        title: orderField,
        field: orderField,
        type: PlutoColumnType.number(),
      ),
    ];
    final List<PlutoRow<dynamic>> rows = <PlutoRow<dynamic>>[
      for (int i = 0; i < rowCount; i++)
        PlutoRow<dynamic>(
          key: rowKey?.call(i),
          cells: <String, PlutoCell>{
            nameField: PlutoCell(value: 'row $i'),
            // A permutation, so sorting moves every row.
            orderField: PlutoCell(value: (i * 3) % rowCount),
          },
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: SizedBox(
            width: 800,
            height: 800,
            child: PlutoGrid(
              columns: columns,
              rows: rows,
              onLoaded: (PlutoGridOnLoadedEvent event) {
                stateManager = event.stateManager;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The names of the rendered rows from top to bottom.
  List<String> visibleOrder(WidgetTester tester) {
    final List<_CountingCell> cells = tester
        .widgetList<_CountingCell>(find.byType(_CountingCell))
        .toList();
    double top(_CountingCell cell) => tester.getTopLeft(find.byWidget(cell)).dy;
    cells.sort((_CountingCell a, _CountingCell b) => top(a).compareTo(top(b)));
    return cells.map((_CountingCell cell) => cell.text).toList();
  }

  List<String> expectedAscending() => <String>[
    for (int order = 0; order < rowCount; order++)
      'row ${List<int>.generate(rowCount, (int i) => i).firstWhere((int i) => (i * 3) % rowCount == order)}',
  ];

  setUp(() {
    _CountingCell.created = 0;
  });

  testWidgets('sorting moves rows with their cell states', (
    WidgetTester tester,
  ) async {
    await buildGrid(tester);
    final int created = _CountingCell.created;

    stateManager.sortAscending(columns[1]);
    await tester.pumpAndSettle();

    expect(_CountingCell.created, created);
    expect(visibleOrder(tester), expectedAscending());
  });

  testWidgets('rows whose key text repeats keep their own places', (
    WidgetTester tester,
  ) async {
    await buildGrid(tester, rowKey: _SameTextKey.new);

    stateManager.sortAscending(columns[1]);
    await tester.pumpAndSettle();
    expect(visibleOrder(tester), expectedAscending());

    stateManager.sortDescending(columns[1]);
    await tester.pumpAndSettle();
    expect(visibleOrder(tester), expectedAscending().reversed.toList());
    expect(tester.takeException(), isNull);
  });

  testWidgets('a title tap sorts at once and two quick taps sort descending', (
    WidgetTester tester,
  ) async {
    await buildGrid(tester);
    final Finder sortGesture = find.descendant(
      of: find.ancestor(
        of: find.text(orderField),
        matching: find.byType(PlutoColumnTitle),
      ),
      matching: find.byKey(
        const ValueKey<String>('ColumnTitleSortableGesture'),
      ),
    );

    await tester.tap(sortGesture);
    // Well under the double-tap timeout.
    await tester.pump(const Duration(milliseconds: 50));
    expect(columns[1].sort, PlutoColumnSort.ascending);

    await tester.tap(sortGesture);
    await tester.pump(const Duration(milliseconds: 50));
    expect(columns[1].sort, PlutoColumnSort.descending);
    await tester.pumpAndSettle();
  });
}
