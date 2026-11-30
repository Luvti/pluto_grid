import 'package:material_ui/material_ui.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';

import '../helper/platform_helper.dart';
import 'columns/pluto_column_resize_handle.dart';
import 'ui.dart';

class PlutoBodyRows extends PlutoStatefulWidget {
  final PlutoGridStateManager stateManager;

  const PlutoBodyRows(
    this.stateManager, {
    super.key,
  });

  @override
  PlutoBodyRowsState createState() => PlutoBodyRowsState();
}

class PlutoBodyRowsState extends PlutoStateWithChange<PlutoBodyRows> {
  List<PlutoColumn> _columns = [];

  List<PlutoRow> _rows = [];

  Map<Key, int>? _rowIndexByKey;

  int? _findRowIndex(Key key) {
    final Map<Key, int> indexes = _rowIndexByKey ??= <Key, int>{
      for (int i = 0; i < _rows.length; i++)
        ValueKey('body_row_${_rows[i].key}'): i,
    };
    return indexes[key];
  }

  late final ScrollController _verticalScroll;

  late final ScrollController _horizontalScroll;

  @override
  PlutoGridStateManager get stateManager => widget.stateManager;

  @override
  void initState() {
    super.initState();

    _horizontalScroll = stateManager.scroll.horizontal!.addAndGet();

    stateManager.scroll.setBodyRowsHorizontal(_horizontalScroll);

    _verticalScroll = stateManager.scroll.vertical!.addAndGet();

    stateManager.scroll.setBodyRowsVertical(_verticalScroll);

    updateState(PlutoNotifierEventForceUpdate.instance);
  }

  @override
  void dispose() {
    _verticalScroll.dispose();

    _horizontalScroll.dispose();

    super.dispose();
  }

  @override
  void updateState(PlutoNotifierEvent event) {
    forceUpdate();

    _columns = _getColumns();

    _rows = stateManager.refRows;

    _rowIndexByKey = null;
  }

  List<PlutoColumn> _getColumns() {
    return stateManager.showFrozenColumn == true
        ? stateManager.bodyColumns
        : stateManager.columns;
  }

  @override
  Widget build(BuildContext context) {
    final scrollbarConfig = stateManager.configuration.scrollbar;

    return PlutoScrollbar(
      verticalController: scrollbarConfig.draggableScrollbar
          ? _verticalScroll
          : null,
      horizontalController: scrollbarConfig.draggableScrollbar
          ? _horizontalScroll
          : null,
      isAlwaysShown: scrollbarConfig.isAlwaysShown,
      onlyDraggingThumb: scrollbarConfig.onlyDraggingThumb,
      enableHover: PlatformHelper.isDesktop,
      enableScrollAfterDragEnd: scrollbarConfig.enableScrollAfterDragEnd,
      thickness: scrollbarConfig.scrollbarThickness,
      thicknessWhileDragging: scrollbarConfig.scrollbarThicknessWhileDragging,
      hoverWidth: scrollbarConfig.hoverWidth,
      mainAxisMargin: scrollbarConfig.mainAxisMargin,
      crossAxisMargin: scrollbarConfig.crossAxisMargin,
      scrollBarColor: scrollbarConfig.scrollBarColor,
      scrollBarTrackColor: scrollbarConfig.scrollBarTrackColor,
      radius: scrollbarConfig.scrollbarRadius,
      radiusWhileDragging: scrollbarConfig.scrollbarRadiusWhileDragging,
      longPressDuration: scrollbarConfig.longPressDuration,
      child: SingleChildScrollView(
        controller: _horizontalScroll,
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: CustomSingleChildLayout(
          delegate: ListResizeDelegate(stateManager, _columns),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ListView.builder(
                findChildIndexCallback: _findRowIndex,
                controller: _verticalScroll,
                scrollDirection: Axis.vertical,
                physics: const ClampingScrollPhysics(),
                itemCount: _rows.length,
                itemExtent: stateManager.rowWrapper != null
                    ? null
                    : stateManager.rowTotalHeight,
                addRepaintBoundaries: false,
                itemBuilder: (ctx, i) {
                  Widget w = PlutoBaseRow(
                    key: ValueKey('body_row_${_rows[i].key}'),
                    rowIdx: i,
                    row: _rows[i],
                    columns: _columns,
                    stateManager: stateManager,
                    visibilityLayout: true,
                    showTrailingResizeGutter: !stateManager.showFrozenColumn,
                  );

                  if (stateManager.rowWrapper != null) {
                    w = stateManager.rowWrapper!(w);
                  }

                  return w;
                },
              ),
              PlutoBodyColumnResizeHandles(
                key: const ValueKey<String>('body_column_resize_handles'),
                stateManager: stateManager,
                columns: _columns,
                showTrailingResizeGutter: !stateManager.showFrozenColumn,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ListResizeDelegate extends SingleChildLayoutDelegate {
  PlutoGridStateManager stateManager;

  List<PlutoColumn> columns;

  ListResizeDelegate(this.stateManager, this.columns)
    : super(relayout: stateManager.resizingChangeNotifier);

  @override
  bool shouldRelayout(covariant SingleChildLayoutDelegate oldDelegate) {
    return true;
  }

  double _getWidth() {
    final double columnsWidth = columns.fold<double>(
      0,
      (double width, PlutoColumn column) => width + column.width,
    );
    final bool showTrailingResizeGutter =
        !stateManager.showFrozenColumn &&
        !stateManager.columnsResizeMode.isNone &&
        columns.isNotEmpty &&
        columns.last.enableDropToResize;

    return columnsWidth +
        (showTrailingResizeGutter
            ? stateManager.style.columnResizeHandleWidth / 2
            : 0);
  }

  @override
  Size getSize(BoxConstraints constraints) {
    return constraints.tighten(width: _getWidth()).biggest;
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return const Offset(0, 0);
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.tighten(width: _getWidth());
  }
}
