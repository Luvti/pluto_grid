import 'package:material_ui/material_ui.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';

import 'columns/pluto_column_resize_handle.dart';
import 'ui.dart';

class PlutoRightFrozenRows extends PlutoStatefulWidget {
  final PlutoGridStateManager stateManager;

  const PlutoRightFrozenRows(
    this.stateManager, {
    super.key,
  });

  @override
  PlutoRightFrozenRowsState createState() => PlutoRightFrozenRowsState();

  /// The key of [row]'s widget in this list. Its key object compares by
  /// identity, so two rows never share a key; the prefix tells this list's
  /// copy of a row from the other lists'.
  static ValueKey<(String, Key)> rowKeyOf(PlutoRow<dynamic> row) =>
      ValueKey<(String, Key)>(('right_frozen_row', row.key));
}

class PlutoRightFrozenRowsState
    extends PlutoStateWithChange<PlutoRightFrozenRows> {
  List<PlutoColumn> _columns = [];

  List<PlutoRow> _rows = [];

  Map<Key, int>? _rowIndexByKey;

  /// Finds where a row moved after sorting, filtering or inserting, so it
  /// keeps its element and cell states; see [PlutoRightFrozenRows.rowKeyOf]. A text key
  /// repeats in large tables: a row key prints as a 5-digit hash. A
  /// remembered index is checked in O(1), so updates that do not move rows
  /// do not walk every row.
  int? _findRowIndex(Key key) {
    if (key is! ValueKey<(String, Key)>) {
      return null;
    }
    final Key rowKey = key.value.$2;
    final int? remembered = _rowIndexByKey?[rowKey];
    if (remembered != null &&
        remembered < _rows.length &&
        identical(_rows[remembered].key, rowKey)) {
      return remembered;
    }
    final Map<Key, int> indexes = _rowIndexByKey = <Key, int>{
      for (int i = 0; i < _rows.length; i++) _rows[i].key: i,
    };
    return indexes[rowKey];
  }

  late final ScrollController _scroll;

  @override
  PlutoGridStateManager get stateManager => widget.stateManager;

  @override
  void initState() {
    super.initState();

    _scroll = stateManager.scroll.vertical!.addAndGet();

    updateState(PlutoNotifierEventForceUpdate.instance);
  }

  @override
  void dispose() {
    _scroll.dispose();

    super.dispose();
  }

  @override
  void updateState(PlutoNotifierEvent event) {
    forceUpdate();

    _columns = stateManager.rightFrozenColumns;

    _rows = stateManager.refRows;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ListView.builder(
          findChildIndexCallback: _findRowIndex,
          controller: _scroll,
          scrollDirection: Axis.vertical,
          physics: const ClampingScrollPhysics(),
          itemCount: _rows.length,
          itemExtent: stateManager.rowTotalHeight,
          itemBuilder: (ctx, i) {
            return PlutoBaseRow(
              key: PlutoRightFrozenRows.rowKeyOf(_rows[i]),
              rowIdx: i,
              row: _rows[i],
              columns: _columns,
              stateManager: stateManager,
            );
          },
        ),
        PlutoBodyColumnResizeHandles(
          key: const ValueKey<String>('right_frozen_column_resize_handles'),
          stateManager: stateManager,
          columns: _columns,
        ),
      ],
    );
  }
}
