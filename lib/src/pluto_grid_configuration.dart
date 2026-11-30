import 'package:collection/collection.dart' show IterableExtension;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';

class PlutoGridConfiguration {
  /// When you select a value in the pop-up grid, it moves down.
  final bool enableMoveDownAfterSelecting;

  /// Moves the current cell when focus reaches the left or right edge in the edit state.
  final bool enableMoveHorizontalInEditing;

  /// [PlutoGridRowSelectionCheckBoxBehavior.none]
  /// Selecting a row does nothing to its checkbox
  ///
  /// [PlutoGridRowSelectionCheckBoxBehavior.checkRow]
  /// Automatically enables the checkbox of the selected rows
  ///
  /// [PlutoGridRowSelectionCheckBoxBehavior.toggleCheckRow]
  /// Automatically toggles the checkbox of the selected rows
  ///
  /// [PlutoGridRowSelectionCheckBoxBehavior.singleRowCheck]
  /// Automatically enables the checkbox of a selected row (if another row is checked via select, the previous one is unchecked)
  ///
  /// [PlutoGridRowSelectionCheckBoxBehavior.singleRowCheck]
  /// Automatically toggles the checkbox of a selected row (if another row is checked via select, the previous one is unchecked)
  ///
  /// Important: Only works with mode: PlutoGridMode.selectWithOneTap,
  final PlutoGridRowSelectionCheckBoxBehavior rowSelectionCheckBoxBehavior;

  /// [PlutoEnterKeyAction.EditingAndMoveDown]
  /// It switches to the editing state, and moves down in the editing state.
  ///
  /// [PlutoEnterKeyAction.EditingAndMoveRight]
  /// It switches to the editing state, and moves to the right in the editing state.
  ///
  /// [PlutoEnterKeyAction.ToggleEditing]
  /// The editing state is toggled and cells are not moved.
  ///
  /// [PlutoEnterKeyAction.None]
  /// There is no action.
  final PlutoGridEnterKeyAction enterKeyAction;

  /// Tab key action type.
  ///
  /// [PlutoGridTabKeyAction.normal]
  /// {@macro pluto_grid_tab_key_action_normal}
  ///
  /// [PlutoGridTabKeyAction.moveToNextOnEdge]
  /// {@macro pluto_grid_tab_key_action_moveToNextOnEdge}
  final PlutoGridTabKeyAction tabKeyAction;

  /// Set custom shortcut keys.
  ///
  /// Refer to the code below to redefine the action of a specific key
  /// or add a new shortcut action.
  /// The example code below overrides the enter key behavior.
  ///
  /// ```dart
  /// shortcut: PlutoGridShortcut(
  ///   actions: {
  ///     ...PlutoGridShortcut.defaultActions,
  ///     LogicalKeySet(LogicalKeyboardKey.enter): CustomEnterKeyAction(),
  ///   },
  /// ),
  ///
  /// class CustomEnterKeyAction extends PlutoGridShortcutAction {
  ///   @override
  ///   void execute({
  ///     required PlutoKeyManagerEvent keyEvent,
  ///     required PlutoGridStateManager stateManager,
  ///   }) {
  ///     print('Pressed enter key.');
  ///   }
  /// }
  /// ```
  final PlutoGridShortcut shortcut;

  /// Set borders of [PlutoGrid] and columns, cells, and rows.
  final PlutoGridStyleConfig style;

  /// Customise scrollbars for desktop usage
  final PlutoGridScrollbarConfig scrollbar;

  /// Customise filter of columns
  final PlutoGridColumnFilterConfig columnFilter;

  /// Automatically adjust the column width or set the width change condition.
  final PlutoGridColumnSizeConfig columnSize;

  final PlutoGridLocaleText localeText;

  /// Viewport widths of columns built beyond each horizontal edge of the body.
  ///
  /// Rows build only the columns in this range, and each row rebuilds when
  /// the range starts or ends in another column. At `0` that happens every
  /// time a column scrolls into view; a table up to
  /// `1 + 2 * columnCacheExtent` viewports wide builds all its columns once.
  /// Rows mounted while the body scrolls vertically build only their visible
  /// columns and add the rest once the rows settle
  /// ([PlutoGridScrollController.verticalScrollSettled]), so the range does
  /// not slow vertical scrolling down.
  final double columnCacheExtent;

  const PlutoGridConfiguration({
    this.enableMoveDownAfterSelecting = false,
    this.enableMoveHorizontalInEditing = false,
    this.rowSelectionCheckBoxBehavior =
        PlutoGridRowSelectionCheckBoxBehavior.none,
    this.enterKeyAction = PlutoGridEnterKeyAction.editingAndMoveDown,
    this.tabKeyAction = PlutoGridTabKeyAction.normal,
    this.shortcut = const PlutoGridShortcut(),
    this.style = const PlutoGridStyleConfig(),
    this.scrollbar = const PlutoGridScrollbarConfig(),
    this.columnFilter = const PlutoGridColumnFilterConfig(),
    this.columnSize = const PlutoGridColumnSizeConfig(),
    this.localeText = const PlutoGridLocaleText(),
    this.columnCacheExtent = 0,
  });

  const PlutoGridConfiguration.dark({
    this.enableMoveDownAfterSelecting = false,
    this.enableMoveHorizontalInEditing = false,
    this.rowSelectionCheckBoxBehavior =
        PlutoGridRowSelectionCheckBoxBehavior.none,
    this.enterKeyAction = PlutoGridEnterKeyAction.editingAndMoveDown,
    this.tabKeyAction = PlutoGridTabKeyAction.normal,
    this.shortcut = const PlutoGridShortcut(),
    this.style = const PlutoGridStyleConfig.dark(),
    this.scrollbar = const PlutoGridScrollbarConfig(),
    this.columnFilter = const PlutoGridColumnFilterConfig(),
    this.columnSize = const PlutoGridColumnSizeConfig(),
    this.localeText = const PlutoGridLocaleText(),
    this.columnCacheExtent = 0,
  });

  void updateLocale() {
    PlutoFilterTypeContains.name = localeText.filterContains;
    PlutoFilterTypeContainsSet.name = localeText.filterContains;
    PlutoFilterTypeNotContains.name = localeText.filterNotContains;
    PlutoFilterTypeNotContainsSet.name = localeText.filterNotContains;
    PlutoFilterTypeEquals.name = localeText.filterEquals;
    PlutoFilterTypeNotEquals.name = localeText.filterNotEquals;
    PlutoFilterTypeStartsWith.name = localeText.filterStartsWith;
    PlutoFilterTypeEndsWith.name = localeText.filterEndsWith;
    PlutoFilterTypeGreaterThan.name = localeText.filterGreaterThan;
    PlutoFilterTypeGreaterThanOrEqualTo.name =
        localeText.filterGreaterThanOrEqualTo;
    PlutoFilterTypeLessThan.name = localeText.filterLessThan;
    PlutoFilterTypeLessThanOrEqualTo.name = localeText.filterLessThanOrEqualTo;
    PlutoFilterTypeBetween.name = localeText.filterBetween;
    PlutoFilterTypeIsEmpty.name = localeText.filterIsEmpty;
    PlutoFilterTypeIsEmptySet.name = localeText.filterIsEmpty;
    PlutoFilterTypeIsNotEmpty.name = localeText.filterIsNotEmpty;
    PlutoFilterTypeIsNotEmptySet.name = localeText.filterIsNotEmpty;
  }

  /// Fired when setConfiguration is called in [PlutoGridStateManager]'s constructor.
  void applyColumnFilter(List<PlutoColumn>? refColumns) {
    if (refColumns == null || refColumns.isEmpty) {
      return;
    }

    final int len = refColumns.length;

    for (int i = 0; i < len; i += 1) {
      final PlutoColumn column = refColumns[i];
      if (column.defaultFilterNullable != null) {
        continue;
      }
      final PlutoFilterType? filter = columnFilter.getDefaultColumnFilter(
        column,
      );
      if (filter != null) {
        column.setDefaultFilter(filter);
      }
    }
  }

  PlutoGridConfiguration copyWith({
    bool? enableMoveDownAfterSelecting,
    bool? enableMoveHorizontalInEditing,
    PlutoGridEnterKeyAction? enterKeyAction,
    PlutoGridTabKeyAction? tabKeyAction,
    PlutoGridShortcut? shortcut,
    PlutoGridStyleConfig? style,
    PlutoGridScrollbarConfig? scrollbar,
    PlutoGridColumnFilterConfig? columnFilter,
    PlutoGridColumnSizeConfig? columnSize,
    PlutoGridLocaleText? localeText,
    double? columnCacheExtent,
  }) {
    return PlutoGridConfiguration(
      enableMoveDownAfterSelecting:
          enableMoveDownAfterSelecting ?? this.enableMoveDownAfterSelecting,
      enableMoveHorizontalInEditing:
          enableMoveHorizontalInEditing ?? this.enableMoveHorizontalInEditing,
      enterKeyAction: enterKeyAction ?? this.enterKeyAction,
      tabKeyAction: tabKeyAction ?? this.tabKeyAction,
      shortcut: shortcut ?? this.shortcut,
      style: style ?? this.style,
      scrollbar: scrollbar ?? this.scrollbar,
      columnFilter: columnFilter ?? this.columnFilter,
      columnSize: columnSize ?? this.columnSize,
      localeText: localeText ?? this.localeText,
      columnCacheExtent: columnCacheExtent ?? this.columnCacheExtent,
    );
  }

  @override
  bool operator ==(covariant Object other) {
    return identical(this, other) ||
        other is PlutoGridConfiguration &&
            runtimeType == other.runtimeType &&
            enableMoveDownAfterSelecting ==
                other.enableMoveDownAfterSelecting &&
            enableMoveHorizontalInEditing ==
                other.enableMoveHorizontalInEditing &&
            enterKeyAction == other.enterKeyAction &&
            tabKeyAction == other.tabKeyAction &&
            shortcut == other.shortcut &&
            style == other.style &&
            scrollbar == other.scrollbar &&
            columnFilter == other.columnFilter &&
            columnSize == other.columnSize &&
            localeText == other.localeText &&
            columnCacheExtent == other.columnCacheExtent;
  }

  @override
  int get hashCode => Object.hash(
    enableMoveDownAfterSelecting,
    enableMoveHorizontalInEditing,
    enterKeyAction,
    tabKeyAction,
    shortcut,
    style,
    scrollbar,
    columnFilter,
    columnSize,
    localeText,
    columnCacheExtent,
  );
}

/// Determines how much of a column boundary is highlighted while resizing.
enum PlutoColumnResizeIndicatorMode {
  /// Highlight only the boundary segment inside the hovered cell or header.
  cell,

  /// Highlight only the leaf column header.
  header,

  /// Highlight one continuous boundary through the column header and all
  /// visible rows, stopping at the last row when it is inside the viewport.
  ///
  /// When column footers are enabled, their matching boundary is highlighted
  /// as a separate segment so an empty rows area is not painted through.
  fullHeight,
}

class PlutoGridStyleConfig {
  const PlutoGridStyleConfig({
    this.enableGridBorderShadow = false,
    this.enableColumnBorderVertical = true,
    this.enableColumnBorderHorizontal = true,
    this.enableCellBorderVertical = true,
    this.enableCellBorderHorizontal = true,
    this.enableRowColorAnimation = false,
    this.enableRowHoverColor = false,
    this.gridBackgroundColor = Colors.white,
    this.rowColor = Colors.white,
    this.oddRowColor,
    this.evenRowColor,
    this.activatedColor = const Color(0xFFDCF5FF),
    Color? columnCheckedColor,
    Color? cellCheckedColor,
    this.rowCheckedColor = const Color(0x11757575),
    this.rowHoveredColor = const Color(0xFFB1B3B7),
    this.cellColorInEditState = Colors.white,
    this.cellColorInReadOnlyState = const Color(0xFFDBDBDC),
    this.cellColorGroupedRow,
    this.dragTargetColumnColor = const Color(0xFFDCF5FF),
    this.iconColor = Colors.black26,
    this.disabledIconColor = Colors.black12,
    this.menuBackgroundColor = Colors.white,
    this.gridBorderColor = const Color(0xFFA1A5AE),
    this.borderColor = const Color(0xFFDDE2EB),
    this.columnBorderWidth = PlutoGridSettings.columnBorderWidth,
    this.rowBorderWidth = PlutoGridSettings.rowBorderWidth,
    this.activatedBorderColor = Colors.lightBlue,
    this.inactivatedBorderColor = const Color(0xFFC4C7CC),
    this.iconSize = 18,
    this.rowHeight = PlutoGridSettings.rowHeight,
    this.columnHeight = PlutoGridSettings.rowHeight,
    this.columnFilterHeight = PlutoGridSettings.rowHeight,
    this.defaultColumnTitlePadding = PlutoGridSettings.columnTitlePadding,
    this.defaultColumnFilterPadding = PlutoGridSettings.columnFilterPadding,
    this.defaultCellPadding = PlutoGridSettings.cellPadding,
    this.columnTextStyle = const TextStyle(
      color: Colors.black,
      decoration: TextDecoration.none,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
    Color? columnUnselectedColor,
    Color? columnActiveColor,
    Color? cellUnselectedColor,
    Color? cellActiveColor,
    this.cellTextStyle = const TextStyle(color: Colors.black, fontSize: 14),
    this.tooltipTextStyle = const TextStyle(color: Colors.black, fontSize: 14),
    this.columnContextIcon = Icons.dehaze,
    this.columnResizeIcon = Icons.code_sharp,
    this.columnFilterIcon = Icons.filter_alt_outlined,
    this.showColumnHeaderIcon = true,
    this.showColumnFilterIcon = true,
    this.columnResizeIndicatorMode = PlutoColumnResizeIndicatorMode.cell,
    this.columnResizeIndicatorColor = Colors.grey,
    this.columnResizeHandleWidth = PlutoGridSettings.columnResizeHandleWidth,
    this.columnResizeIndicatorWidth =
        PlutoGridSettings.columnResizeHandleActiveWidth,
    this.columnResizeIndicatorAnimationDuration =
        PlutoGridSettings.columnResizeIndicatorAnimationDuration,
    this.columnResizeCursorDelay = PlutoGridSettings.columnResizeCursorDelay,
    this.columnResizeIndicatorHoverDelay =
        PlutoGridSettings.columnResizeIndicatorHoverDelay,
    this.columnResizeRequiresDwell = false,
    this.columnAscendingIcon,
    this.columnDescendingIcon,
    this.rowGroupExpandedIcon = Icons.keyboard_arrow_down,
    this.rowGroupCollapsedIcon = const IconData(
      0xe355,
      matchTextDirection: true,
      fontFamily: 'MaterialIcons',
    ),
    this.rowGroupEmptyIcon = Icons.noise_control_off,
    this.gridBorderRadius = BorderRadius.zero,
    this.gridPopupBorderRadius = BorderRadius.zero,
    this.addIconColor,
    this.removeIconColor,
    this.gridPadding = PlutoGridSettings.gridPadding,
    this.gridBorderWidth = PlutoGridSettings.gridBorderWidth,
    this.filterHeaderColor,
    this.filterHeaderIconColor,
    //
    this.columnHeaderTextStyle,
    this.filterTextStyle,
    this.filterHintTextStyle,
    //
  }) : assert(
         columnResizeHandleWidth > 0,
         'columnResizeHandleWidth must be greater than zero.',
       ),
       assert(
         columnResizeIndicatorWidth >= 0,
         'columnResizeIndicatorWidth must not be negative.',
       ),
       columnCheckedColor = columnCheckedColor ?? activatedColor,
       cellCheckedColor = cellCheckedColor ?? activatedColor,
       columnUnselectedColor = columnUnselectedColor ?? iconColor,
       columnActiveColor = columnActiveColor ?? activatedBorderColor,
       cellUnselectedColor = cellUnselectedColor ?? iconColor,
       cellActiveColor = cellActiveColor ?? activatedBorderColor;

  const PlutoGridStyleConfig.dark({
    this.enableGridBorderShadow = false,
    this.enableColumnBorderVertical = true,
    this.enableColumnBorderHorizontal = true,
    this.enableCellBorderVertical = true,
    this.enableCellBorderHorizontal = true,
    this.enableRowColorAnimation = false,
    this.enableRowHoverColor = false,
    this.gridBackgroundColor = const Color(0xFF111111),
    this.rowColor = const Color(0xFF111111),
    this.oddRowColor,
    this.evenRowColor,
    this.activatedColor = const Color(0xFF313131),
    Color? columnCheckedColor,
    Color? cellCheckedColor,
    this.rowCheckedColor = const Color(0x11202020),
    this.rowHoveredColor = const Color(0xFF3D3D3D),
    this.cellColorInEditState = const Color(0xFF666666),
    this.cellColorInReadOnlyState = const Color(0xFF222222),
    this.cellColorGroupedRow,
    this.dragTargetColumnColor = const Color(0xFF313131),
    this.iconColor = Colors.white38,
    this.disabledIconColor = Colors.white12,
    this.menuBackgroundColor = const Color(0xFF414141),
    this.gridBorderColor = const Color(0xFF666666),
    this.borderColor = const Color(0xFF222222),
    this.columnBorderWidth = PlutoGridSettings.columnBorderWidth,
    this.rowBorderWidth = PlutoGridSettings.rowBorderWidth,
    this.activatedBorderColor = const Color(0xFFFFFFFF),
    this.inactivatedBorderColor = const Color(0xFF666666),
    this.iconSize = 18,
    this.rowHeight = PlutoGridSettings.rowHeight,
    this.columnHeight = PlutoGridSettings.rowHeight,
    this.columnFilterHeight = PlutoGridSettings.rowHeight,
    this.defaultColumnTitlePadding = PlutoGridSettings.columnTitlePadding,
    this.defaultColumnFilterPadding = PlutoGridSettings.columnFilterPadding,
    this.defaultCellPadding = PlutoGridSettings.cellPadding,
    this.columnTextStyle = const TextStyle(
      color: Colors.white,
      decoration: TextDecoration.none,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
    Color? columnUnselectedColor,
    Color? columnActiveColor,
    Color? cellUnselectedColor,
    Color? cellActiveColor,
    this.cellTextStyle = const TextStyle(color: Colors.white, fontSize: 14),
    this.tooltipTextStyle = const TextStyle(color: Colors.white, fontSize: 14),
    this.columnContextIcon = Icons.dehaze,
    this.columnResizeIcon = Icons.code_sharp,
    this.columnFilterIcon = Icons.filter_alt_outlined,
    this.showColumnHeaderIcon = true,
    this.showColumnFilterIcon = true,
    this.columnResizeIndicatorMode = PlutoColumnResizeIndicatorMode.cell,
    this.columnResizeIndicatorColor = Colors.grey,
    this.columnResizeHandleWidth = PlutoGridSettings.columnResizeHandleWidth,
    this.columnResizeIndicatorWidth =
        PlutoGridSettings.columnResizeHandleActiveWidth,
    this.columnResizeIndicatorAnimationDuration =
        PlutoGridSettings.columnResizeIndicatorAnimationDuration,
    this.columnResizeCursorDelay = PlutoGridSettings.columnResizeCursorDelay,
    this.columnResizeIndicatorHoverDelay =
        PlutoGridSettings.columnResizeIndicatorHoverDelay,
    this.columnResizeRequiresDwell = false,
    this.columnAscendingIcon,
    this.columnDescendingIcon,
    this.rowGroupExpandedIcon = Icons.keyboard_arrow_down,
    this.rowGroupCollapsedIcon = const IconData(
      0xe355,
      matchTextDirection: true,
      fontFamily: 'MaterialIcons',
    ),
    this.rowGroupEmptyIcon = Icons.noise_control_off,
    this.gridBorderRadius = BorderRadius.zero,
    this.gridPopupBorderRadius = BorderRadius.zero,
    this.addIconColor,
    this.removeIconColor,
    this.filterHeaderColor,
    this.filterHeaderIconColor,
    //
    this.columnHeaderTextStyle,
    this.filterTextStyle,
    this.filterHintTextStyle,
    //
    this.gridPadding = PlutoGridSettings.gridPadding,
    this.gridBorderWidth = PlutoGridSettings.gridBorderWidth,
  }) : assert(
         columnResizeHandleWidth > 0,
         'columnResizeHandleWidth must be greater than zero.',
       ),
       assert(
         columnResizeIndicatorWidth >= 0,
         'columnResizeIndicatorWidth must not be negative.',
       ),
       columnCheckedColor = columnCheckedColor ?? activatedColor,
       cellCheckedColor = cellCheckedColor ?? activatedColor,
       columnUnselectedColor = columnUnselectedColor ?? iconColor,
       columnActiveColor = columnActiveColor ?? activatedBorderColor,
       cellUnselectedColor = cellUnselectedColor ?? iconColor,
       cellActiveColor = cellActiveColor ?? activatedBorderColor;

  /// Enable borderShadow in [PlutoGrid].
  final bool enableGridBorderShadow;

  /// Enable the vertical border of [PlutoColumn] and [PlutoColumnGroup].
  final bool enableColumnBorderVertical;

  /// Enable the horizontal border of [PlutoColumn] and [PlutoColumnGroup].
  final bool enableColumnBorderHorizontal;

  /// Enable the vertical border of [PlutoCell].
  final bool enableCellBorderVertical;

  /// Enable the horizontal border of [PlutoCell].
  final bool enableCellBorderHorizontal;

  /// Animation of background color transition of rows,
  /// such as when the current row or rows are dragged.
  final bool enableRowColorAnimation;

  /// Hover effect on rows.
  /// If true, the background color of the row changes to [rowHoveredColor]
  /// when the mouse hovers over it.
  /// If false, the background color of the row does not change and
  /// the background color of the row is the same as [rowColor].
  /// [rowHoveredColor] is therefore not used.
  final bool enableRowHoverColor;

  final Color gridBackgroundColor;

  /// Default row background color
  ///
  /// If [PlutoGrid.rowColorCallback] is set, rowColorCallback takes precedence.
  final Color rowColor;

  /// Background color for odd rows
  ///
  /// The first row, which is number 0, is treated as an odd row.
  /// If [PlutoGrid.rowColorCallback] is set, rowColorCallback takes precedence.
  final Color? oddRowColor;

  /// Background color for even rows
  ///
  /// The row with number 1 is treated as an even row.
  /// If [PlutoGrid.rowColorCallback] is set, rowColorCallback takes precedence.
  final Color? evenRowColor;

  /// Activated Color. (Current or Selected row, cell)
  final Color activatedColor;

  /// Checked Color for the column title. (Checked rows)
  final Color columnCheckedColor;

  /// Checked Color for the cell. (Checked rows)
  final Color cellCheckedColor;

  /// Checked Color for the row. (Checked rows)
  final Color rowCheckedColor;

  /// Hovered Color. (Currently hovered row)
  final Color rowHoveredColor;

  /// Cell color in edit state. (only current cell)
  final Color cellColorInEditState;

  /// Cell color in read-only state
  final Color cellColorInReadOnlyState;

  /// Background color of cells grouped by column.
  final Color? cellColorGroupedRow;

  /// The background color of the column to be dragged.
  /// When moving a column by dragging it.
  final Color dragTargetColumnColor;

  /// Icon color. (column menu, cell of popup type, pagination plugin)
  final Color iconColor;

  final Color? addIconColor;
  final Color? removeIconColor;

  /// Disabled icon color. (pagination plugin)
  final Color disabledIconColor;

  /// BackgroundColor of Popup menu. (column menu)
  final Color menuBackgroundColor;

  /// Set the border color of [PlutoGrid].
  final Color gridBorderColor;

  /// Set the border color of the widgets inside [PlutoGrid].
  ///
  /// Border color is set
  /// for [PlutoColumn], [PlutoColumnGroup], [PlutoCell], [PlutoRow], etc.
  final Color borderColor;

  /// Width of the painted vertical divider between columns.
  ///
  /// This does not change the larger invisible resize hit target.
  final double columnBorderWidth;

  /// Width of the painted horizontal divider between rows.
  final double rowBorderWidth;

  /// Border color set when widgets such as [PlutoRow] and [PlutoCell]
  /// receive focus or are currently selected.
  final Color activatedBorderColor;

  /// Border color set when widgets such as [PlutoRow] and [PlutoCell] lose focus.
  final Color inactivatedBorderColor;

  /// Icon size. (column menu, cell of popup type)
  final double iconSize;

  /// Height of a row.
  final double rowHeight;

  /// Height of column.
  final double columnHeight;

  /// Height of column filter.
  final double columnFilterHeight;

  /// Customise column title padding
  /// If there is no titlePadding of PlutoColumn,
  /// it is the title padding of the default column.
  final EdgeInsets defaultColumnTitlePadding;

  final EdgeInsets defaultColumnFilterPadding;

  /// Customise cell padding
  /// If there is no cellPadding of PlutoColumn,
  /// it is the padding value of cell.
  final EdgeInsets defaultCellPadding;

  /// Column - text style
  final TextStyle columnTextStyle;
  final TextStyle? columnHeaderTextStyle;

  /// Unselected color of the column.
  final Color columnUnselectedColor;

  /// Active color of the column.
  final Color columnActiveColor;

  /// Unselected color of the default cell.
  final Color cellUnselectedColor;

  /// Active color of the default cell.
  final Color cellActiveColor;

  /// Cell - text style
  final TextStyle cellTextStyle;
  final TextStyle? filterTextStyle;
  final TextStyle? filterHintTextStyle;

  /// Cell - text style
  final TextStyle tooltipTextStyle;

  /// Icon that can open a pop-up menu next to the column title
  /// when [enableContextMenu] of [PlutoColumn] is true.
  final IconData columnContextIcon;

  /// If enableContextMenu of PlutoColumn is false and enableDropToResize is true,
  /// only the width of the column can be adjusted.
  final IconData columnResizeIcon;

  /// Icon displayed next to a column title while that column is filtered.
  final IconData columnFilterIcon;

  /// Whether context-menu and resize icons are shown in column headers.
  ///
  /// This does not hide active sort indicators. A column can override this
  /// value with [PlutoColumn.showColumnHeaderIcon].
  final bool showColumnHeaderIcon;

  /// Whether filter icons are enabled in column headers.
  ///
  /// Without a custom filter action, an icon is displayed only while its
  /// column is filtered. A column can override this value with
  /// [PlutoColumn.showColumnFilterIcon].
  final bool showColumnFilterIcon;

  /// Controls how the active column resize boundary is highlighted.
  ///
  /// A column can override this value with
  /// [PlutoColumn.columnResizeIndicatorMode].
  final PlutoColumnResizeIndicatorMode columnResizeIndicatorMode;

  /// Color of the active column resize divider.
  final Color columnResizeIndicatorColor;

  /// Total width of the invisible pointer target around a column boundary.
  ///
  /// Half of this width is placed on each side of the painted divider.
  final double columnResizeHandleWidth;

  /// Width of the painted divider while the boundary is active.
  final double columnResizeIndicatorWidth;

  /// Duration of the active divider width transition.
  final Duration columnResizeIndicatorAnimationDuration;

  /// Time the pointer must remain over a boundary before the resize cursor
  /// appears.
  ///
  /// Dragging bypasses this delay.
  final Duration columnResizeCursorDelay;

  /// Time the pointer must remain over a boundary before its divider appears.
  ///
  /// An actual drag bypasses this delay so the interaction never feels
  /// unresponsive.
  final Duration columnResizeIndicatorHoverDelay;

  /// Whether a mouse resizes only after resting on a boundary for
  /// [columnResizeCursorDelay], when the resize cursor appears.
  ///
  /// Until then a press on the boundary reaches the cells, and the dwell
  /// starts again while the grid scrolls, so boundaries that slide under a
  /// resting pointer do not become resize targets. Touch resizes at once.
  final bool columnResizeRequiresDwell;

  /// Ascending icon when sorting a column.
  ///
  /// If no value is specified, the default icon is set.
  /// An icon without glyph data or with size zero hides the indicator without
  /// reserving space in the header.
  final Icon? columnAscendingIcon;

  /// Descending icon when sorting a column.
  ///
  /// If no value is specified, the default icon is set.
  /// An icon without glyph data or with size zero hides the indicator without
  /// reserving space in the header.
  final Icon? columnDescendingIcon;

  /// Icon when RowGroup is expanded.
  final IconData rowGroupExpandedIcon;

  /// Icon when RowGroup is collapsed.
  final IconData rowGroupCollapsedIcon;

  /// Icon when RowGroup is empty.
  final IconData rowGroupEmptyIcon;

  /// Apply the border radius of [PlutoGrid].
  final BorderRadiusGeometry gridBorderRadius;

  /// Apply border radius to popup opened inside [PlutoGrid].
  final BorderRadiusGeometry gridPopupBorderRadius;

  /// Defaults to [PlutoGridSettings.gridPadding]
  final double gridPadding;

  /// Defaults to [PlutoGridSettings.gridBorderWidth]
  final double gridBorderWidth;

  /// Set color of filter popup header
  final Color? filterHeaderColor;

  /// Set color of filter popup header icon
  final Color? filterHeaderIconColor;

  PlutoGridStyleConfig copyWith({
    bool? enableGridBorderShadow,
    bool? enableColumnBorderVertical,
    bool? enableColumnBorderHorizontal,
    bool? enableCellBorderVertical,
    bool? enableCellBorderHorizontal,
    bool? enableRowColorAnimation,
    Color? gridBackgroundColor,
    Color? rowColor,
    PlutoOptional<Color?>? oddRowColor,
    PlutoOptional<Color?>? evenRowColor,
    Color? activatedColor,
    Color? columnCheckedColor,
    Color? cellCheckedColor,
    Color? cellColorInEditState,
    Color? cellColorInReadOnlyState,
    PlutoOptional<Color?>? cellColorGroupedRow,
    Color? dragTargetColumnColor,
    Color? iconColor,
    Color? disabledIconColor,
    Color? menuBackgroundColor,
    Color? gridBorderColor,
    Color? borderColor,
    double? columnBorderWidth,
    double? rowBorderWidth,
    Color? activatedBorderColor,
    Color? inactivatedBorderColor,
    double? iconSize,
    double? rowHeight,
    double? columnHeight,
    double? columnFilterHeight,
    EdgeInsets? defaultColumnTitlePadding,
    EdgeInsets? defaultColumnFilterPadding,
    EdgeInsets? defaultCellPadding,
    TextStyle? columnTextStyle,
    Color? columnUnselectedColor,
    Color? columnActiveColor,
    Color? cellUnselectedColor,
    Color? cellActiveColor,
    TextStyle? cellTextStyle,
    TextStyle? tooltipTextStyle,
    IconData? columnContextIcon,
    IconData? columnResizeIcon,
    IconData? columnFilterIcon,
    bool? showColumnHeaderIcon,
    bool? showColumnFilterIcon,
    PlutoColumnResizeIndicatorMode? columnResizeIndicatorMode,
    Color? columnResizeIndicatorColor,
    double? columnResizeHandleWidth,
    double? columnResizeIndicatorWidth,
    Duration? columnResizeIndicatorAnimationDuration,
    Duration? columnResizeCursorDelay,
    Duration? columnResizeIndicatorHoverDelay,
    bool? columnResizeRequiresDwell,
    PlutoOptional<Icon?>? columnAscendingIcon,
    PlutoOptional<Icon?>? columnDescendingIcon,
    IconData? rowGroupExpandedIcon,
    IconData? rowGroupCollapsedIcon,
    IconData? rowGroupEmptyIcon,
    BorderRadiusGeometry? gridBorderRadius,
    BorderRadiusGeometry? gridPopupBorderRadius,
    double? gridPadding,
    double? gridBorderWidth,
  }) {
    return PlutoGridStyleConfig(
      enableGridBorderShadow:
          enableGridBorderShadow ?? this.enableGridBorderShadow,
      enableColumnBorderVertical:
          enableColumnBorderVertical ?? this.enableColumnBorderVertical,
      enableColumnBorderHorizontal:
          enableColumnBorderHorizontal ?? this.enableColumnBorderHorizontal,
      enableCellBorderVertical:
          enableCellBorderVertical ?? this.enableCellBorderVertical,
      enableCellBorderHorizontal:
          enableCellBorderHorizontal ?? this.enableCellBorderHorizontal,
      enableRowColorAnimation:
          enableRowColorAnimation ?? this.enableRowColorAnimation,
      gridBackgroundColor: gridBackgroundColor ?? this.gridBackgroundColor,
      rowColor: rowColor ?? this.rowColor,
      oddRowColor: oddRowColor == null ? this.oddRowColor : oddRowColor.value,
      evenRowColor: evenRowColor == null
          ? this.evenRowColor
          : evenRowColor.value,
      activatedColor: activatedColor ?? this.activatedColor,
      columnCheckedColor: columnCheckedColor ?? this.columnCheckedColor,
      cellCheckedColor: cellCheckedColor ?? this.cellCheckedColor,
      cellColorInEditState: cellColorInEditState ?? this.cellColorInEditState,
      cellColorInReadOnlyState:
          cellColorInReadOnlyState ?? this.cellColorInReadOnlyState,
      cellColorGroupedRow: cellColorGroupedRow == null
          ? this.cellColorGroupedRow
          : cellColorGroupedRow.value,
      dragTargetColumnColor:
          dragTargetColumnColor ?? this.dragTargetColumnColor,
      iconColor: iconColor ?? this.iconColor,
      disabledIconColor: disabledIconColor ?? this.disabledIconColor,
      menuBackgroundColor: menuBackgroundColor ?? this.menuBackgroundColor,
      gridBorderColor: gridBorderColor ?? this.gridBorderColor,
      borderColor: borderColor ?? this.borderColor,
      columnBorderWidth: columnBorderWidth ?? this.columnBorderWidth,
      rowBorderWidth: rowBorderWidth ?? this.rowBorderWidth,
      activatedBorderColor: activatedBorderColor ?? this.activatedBorderColor,
      inactivatedBorderColor:
          inactivatedBorderColor ?? this.inactivatedBorderColor,
      iconSize: iconSize ?? this.iconSize,
      rowHeight: rowHeight ?? this.rowHeight,
      columnHeight: columnHeight ?? this.columnHeight,
      columnFilterHeight: columnFilterHeight ?? this.columnFilterHeight,
      defaultColumnTitlePadding:
          defaultColumnTitlePadding ?? this.defaultColumnTitlePadding,
      defaultColumnFilterPadding:
          defaultColumnFilterPadding ?? this.defaultColumnFilterPadding,
      defaultCellPadding: defaultCellPadding ?? this.defaultCellPadding,
      columnTextStyle: columnTextStyle ?? this.columnTextStyle,
      columnUnselectedColor:
          columnUnselectedColor ?? this.columnUnselectedColor,
      columnActiveColor: columnActiveColor ?? this.columnActiveColor,
      cellUnselectedColor: cellUnselectedColor ?? this.cellUnselectedColor,
      cellActiveColor: cellActiveColor ?? this.cellActiveColor,
      cellTextStyle: cellTextStyle ?? this.cellTextStyle,
      columnContextIcon: columnContextIcon ?? this.columnContextIcon,
      columnResizeIcon: columnResizeIcon ?? this.columnResizeIcon,
      columnFilterIcon: columnFilterIcon ?? this.columnFilterIcon,
      showColumnHeaderIcon: showColumnHeaderIcon ?? this.showColumnHeaderIcon,
      showColumnFilterIcon: showColumnFilterIcon ?? this.showColumnFilterIcon,
      columnResizeIndicatorMode:
          columnResizeIndicatorMode ?? this.columnResizeIndicatorMode,
      columnResizeIndicatorColor:
          columnResizeIndicatorColor ?? this.columnResizeIndicatorColor,
      columnResizeHandleWidth:
          columnResizeHandleWidth ?? this.columnResizeHandleWidth,
      columnResizeIndicatorWidth:
          columnResizeIndicatorWidth ?? this.columnResizeIndicatorWidth,
      columnResizeIndicatorAnimationDuration:
          columnResizeIndicatorAnimationDuration ??
          this.columnResizeIndicatorAnimationDuration,
      columnResizeCursorDelay:
          columnResizeCursorDelay ?? this.columnResizeCursorDelay,
      columnResizeIndicatorHoverDelay:
          columnResizeIndicatorHoverDelay ??
          this.columnResizeIndicatorHoverDelay,
      columnResizeRequiresDwell:
          columnResizeRequiresDwell ?? this.columnResizeRequiresDwell,
      columnAscendingIcon: columnAscendingIcon == null
          ? this.columnAscendingIcon
          : columnAscendingIcon.value,
      columnDescendingIcon: columnDescendingIcon == null
          ? this.columnDescendingIcon
          : columnDescendingIcon.value,
      rowGroupExpandedIcon: rowGroupExpandedIcon ?? this.rowGroupExpandedIcon,
      rowGroupCollapsedIcon:
          rowGroupCollapsedIcon ?? this.rowGroupCollapsedIcon,
      rowGroupEmptyIcon: rowGroupEmptyIcon ?? this.rowGroupEmptyIcon,
      gridBorderRadius: gridBorderRadius ?? this.gridBorderRadius,
      gridPopupBorderRadius:
          gridPopupBorderRadius ?? this.gridPopupBorderRadius,
      tooltipTextStyle: tooltipTextStyle ?? this.tooltipTextStyle,
      gridPadding: gridPadding ?? this.gridPadding,
      gridBorderWidth: gridBorderWidth ?? this.gridBorderWidth,
      filterHeaderColor: filterHeaderColor ?? filterHeaderColor,
      filterHeaderIconColor: filterHeaderIconColor ?? filterHeaderIconColor,
    );
  }

  @override
  bool operator ==(covariant Object other) {
    return identical(this, other) ||
        other is PlutoGridStyleConfig &&
            runtimeType == other.runtimeType &&
            enableGridBorderShadow == other.enableGridBorderShadow &&
            enableColumnBorderVertical == other.enableColumnBorderVertical &&
            enableColumnBorderHorizontal ==
                other.enableColumnBorderHorizontal &&
            enableCellBorderVertical == other.enableCellBorderVertical &&
            enableCellBorderHorizontal == other.enableCellBorderHorizontal &&
            enableRowColorAnimation == other.enableRowColorAnimation &&
            gridBackgroundColor == other.gridBackgroundColor &&
            rowColor == other.rowColor &&
            oddRowColor == other.oddRowColor &&
            evenRowColor == other.evenRowColor &&
            activatedColor == other.activatedColor &&
            columnCheckedColor == other.columnCheckedColor &&
            cellCheckedColor == other.cellCheckedColor &&
            cellColorInEditState == other.cellColorInEditState &&
            cellColorInReadOnlyState == other.cellColorInReadOnlyState &&
            cellColorGroupedRow == other.cellColorGroupedRow &&
            dragTargetColumnColor == other.dragTargetColumnColor &&
            iconColor == other.iconColor &&
            disabledIconColor == other.disabledIconColor &&
            menuBackgroundColor == other.menuBackgroundColor &&
            gridBorderColor == other.gridBorderColor &&
            borderColor == other.borderColor &&
            columnBorderWidth == other.columnBorderWidth &&
            rowBorderWidth == other.rowBorderWidth &&
            activatedBorderColor == other.activatedBorderColor &&
            inactivatedBorderColor == other.inactivatedBorderColor &&
            iconSize == other.iconSize &&
            rowHeight == other.rowHeight &&
            columnHeight == other.columnHeight &&
            columnFilterHeight == other.columnFilterHeight &&
            defaultColumnTitlePadding == other.defaultColumnTitlePadding &&
            defaultColumnFilterPadding == other.defaultColumnFilterPadding &&
            defaultCellPadding == other.defaultCellPadding &&
            columnTextStyle == other.columnTextStyle &&
            columnUnselectedColor == other.columnUnselectedColor &&
            columnActiveColor == other.columnActiveColor &&
            cellUnselectedColor == other.cellUnselectedColor &&
            cellActiveColor == other.cellActiveColor &&
            cellTextStyle == other.cellTextStyle &&
            tooltipTextStyle == other.tooltipTextStyle &&
            columnContextIcon == other.columnContextIcon &&
            columnResizeIcon == other.columnResizeIcon &&
            columnFilterIcon == other.columnFilterIcon &&
            showColumnHeaderIcon == other.showColumnHeaderIcon &&
            showColumnFilterIcon == other.showColumnFilterIcon &&
            columnResizeIndicatorMode == other.columnResizeIndicatorMode &&
            columnResizeIndicatorColor == other.columnResizeIndicatorColor &&
            columnResizeHandleWidth == other.columnResizeHandleWidth &&
            columnResizeIndicatorWidth == other.columnResizeIndicatorWidth &&
            columnResizeIndicatorAnimationDuration ==
                other.columnResizeIndicatorAnimationDuration &&
            columnResizeCursorDelay == other.columnResizeCursorDelay &&
            columnResizeIndicatorHoverDelay ==
                other.columnResizeIndicatorHoverDelay &&
            columnResizeRequiresDwell == other.columnResizeRequiresDwell &&
            columnAscendingIcon == other.columnAscendingIcon &&
            columnDescendingIcon == other.columnDescendingIcon &&
            rowGroupExpandedIcon == other.rowGroupExpandedIcon &&
            rowGroupCollapsedIcon == other.rowGroupCollapsedIcon &&
            rowGroupEmptyIcon == other.rowGroupEmptyIcon &&
            gridBorderRadius == other.gridBorderRadius &&
            gridPopupBorderRadius == other.gridPopupBorderRadius &&
            gridPadding == other.gridPadding &&
            gridBorderWidth == other.gridBorderWidth;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    enableGridBorderShadow,
    enableColumnBorderVertical,
    enableColumnBorderHorizontal,
    enableCellBorderVertical,
    enableCellBorderHorizontal,
    enableRowColorAnimation,
    gridBackgroundColor,
    rowColor,
    oddRowColor,
    evenRowColor,
    activatedColor,
    columnCheckedColor,
    cellCheckedColor,
    cellColorInEditState,
    cellColorInReadOnlyState,
    cellColorGroupedRow,
    dragTargetColumnColor,
    iconColor,
    disabledIconColor,
    menuBackgroundColor,
    gridBorderColor,
    borderColor,
    columnBorderWidth,
    rowBorderWidth,
    activatedBorderColor,
    inactivatedBorderColor,
    iconSize,
    rowHeight,
    columnHeight,
    columnFilterHeight,
    defaultColumnTitlePadding,
    defaultColumnFilterPadding,
    defaultCellPadding,
    columnTextStyle,
    columnUnselectedColor,
    columnActiveColor,
    cellUnselectedColor,
    cellActiveColor,
    cellTextStyle,
    tooltipTextStyle,
    columnContextIcon,
    columnResizeIcon,
    columnFilterIcon,
    showColumnHeaderIcon,
    showColumnFilterIcon,
    columnResizeIndicatorMode,
    columnResizeIndicatorColor,
    columnResizeHandleWidth,
    columnResizeIndicatorWidth,
    columnResizeIndicatorAnimationDuration,
    columnResizeCursorDelay,
    columnResizeIndicatorHoverDelay,
    columnResizeRequiresDwell,
    columnAscendingIcon,
    columnDescendingIcon,
    rowGroupExpandedIcon,
    rowGroupCollapsedIcon,
    rowGroupEmptyIcon,
    gridBorderRadius,
    gridPopupBorderRadius,
    gridPadding,
    gridBorderWidth,
  ]);
}

/// Allows to customise scrollbars "look and feel"
/// The general feature is making vertical scrollbar draggable and therefore more useful
/// for desktop systems. Set [draggableScrollbar] to true to achieve this behavior. Also
/// changing [isAlwaysShown] to true is recommended for more usability at desktops.
class PlutoGridScrollbarConfig {
  const PlutoGridScrollbarConfig({
    this.draggableScrollbar = true,
    this.isAlwaysShown = true,
    this.onlyDraggingThumb = true,
    this.enableScrollAfterDragEnd = true,
    this.scrollbarThickness = PlutoScrollbar.defaultThickness,
    this.scrollbarThicknessWhileDragging =
        PlutoScrollbar.defaultThicknessWhileDragging,
    this.hoverWidth = PlutoScrollbar.defaultScrollbarHoverWidth,
    this.mainAxisMargin,
    this.crossAxisMargin,
    this.scrollBarColor,
    this.scrollBarTrackColor,
    this.scrollbarRadius = PlutoScrollbar.defaultRadius,
    this.scrollbarRadiusWhileDragging =
        PlutoScrollbar.defaultRadiusWhileDragging,
    this.longPressDuration,
    this.dragDevices,
  });

  final bool draggableScrollbar;

  final bool isAlwaysShown;

  /// If [onlyDraggingThumb] is false, scrolling can be done by dragging the track area.
  final bool onlyDraggingThumb;

  /// If you release the scroll bar after scrolling,
  /// the scroll bar moves further according to the moving speed.
  ///
  /// If set to false,
  /// the scroll bar will stop moving as soon as the scroll bar is released.
  final bool enableScrollAfterDragEnd;

  final double scrollbarThickness;

  final double scrollbarThicknessWhileDragging;

  final double hoverWidth;

  final double? mainAxisMargin;

  final double? crossAxisMargin;

  /// ScrollBar Color
  final Color? scrollBarColor;

  /// ScrollBar Track Color
  final Color? scrollBarTrackColor;

  final Radius scrollbarRadius;

  final Radius scrollbarRadiusWhileDragging;

  /// Set the long press time of the scroll bar. 100 ms if not set.
  final Duration? longPressDuration;

  final Set<PointerDeviceKind>? dragDevices;

  @override
  bool operator ==(covariant Object other) {
    return identical(this, other) ||
        other is PlutoGridScrollbarConfig &&
            runtimeType == other.runtimeType &&
            draggableScrollbar == other.draggableScrollbar &&
            isAlwaysShown == other.isAlwaysShown &&
            onlyDraggingThumb == other.onlyDraggingThumb &&
            enableScrollAfterDragEnd == other.enableScrollAfterDragEnd &&
            scrollbarThickness == other.scrollbarThickness &&
            scrollbarThicknessWhileDragging ==
                other.scrollbarThicknessWhileDragging &&
            hoverWidth == other.hoverWidth &&
            mainAxisMargin == other.mainAxisMargin &&
            crossAxisMargin == other.crossAxisMargin &&
            scrollBarColor == other.scrollBarColor &&
            scrollBarTrackColor == other.scrollBarTrackColor &&
            scrollbarRadius == other.scrollbarRadius &&
            scrollbarRadiusWhileDragging ==
                other.scrollbarRadiusWhileDragging &&
            longPressDuration == other.longPressDuration &&
            dragDevices == other.dragDevices;
  }

  @override
  int get hashCode => Object.hash(
    draggableScrollbar,
    isAlwaysShown,
    onlyDraggingThumb,
    enableScrollAfterDragEnd,
    scrollbarThickness,
    scrollbarThicknessWhileDragging,
    hoverWidth,
    mainAxisMargin,
    crossAxisMargin,
    scrollBarColor,
    scrollBarTrackColor,
    scrollbarRadius,
    scrollbarRadiusWhileDragging,
    longPressDuration,
    dragDevices,
  );
}

class PlutoGridColumnFilterConfig {
  /// # Set the filter information of the column.
  ///
  /// **Return the value returned by [resolveDefaultColumnFilter] through the resolver function.**
  /// **Prevents errors returning filter that are not in the [filters] list.**
  ///
  /// The value of returning from resolveDefaultColumnFilter
  /// becomes the condition of TextField below the column or
  /// is set as the default filter when calling the column popup.
  ///
  /// ```dart
  ///
  /// var filterConfig = PlutoColumnFilterConfig(
  ///   filters: const [
  ///     ...FilterHelper.defaultFilters,
  ///     // custom filter
  ///     ClassYouImplemented(),
  ///   ],
  ///   resolveDefaultColumnFilter: (column, resolver) {
  ///     if (column.field == 'text') {
  ///       return resolver<PlutoFilterTypeContains>();
  ///     } else if (column.field == 'number') {
  ///       return resolver<PlutoFilterTypeGreaterThan>();
  ///     } else if (column.field == 'date') {
  ///       return resolver<PlutoFilterTypeLessThan>();
  ///     } else if (column.field == 'select') {
  ///       return resolver<ClassYouImplemented>();
  ///     }
  ///
  ///     return resolver<PlutoFilterTypeContains>();
  ///   },
  /// );
  ///
  /// class ClassYouImplemented implements PlutoFilterType {
  ///   String get title => 'Custom contains';
  ///
  ///   get compare => ({
  ///         String base,
  ///         String search,
  ///         PlutoColumn column,
  ///       }) {
  ///         var keys = search.split(',').map((e) => e.toUpperCase()).toList();
  ///
  ///         return keys.contains(base.toUpperCase());
  ///       };
  ///
  ///   const ClassYouImplemented();
  /// }
  /// ```
  const PlutoGridColumnFilterConfig({
    List<PlutoFilterType>? Function({
      required PlutoColumnTypeEnum type,
      String? field,
    })?
    filters,
    PlutoFilterType? Function({
      required PlutoColumnTypeEnum type,
      required String field,
    })?
    resolveDefaultColumnFilter,
    int? debounceMilliseconds,
  }) : _userFilters = filters,
       _userResolveDefaultColumnFilter = resolveDefaultColumnFilter,
       _debounceMilliseconds = debounceMilliseconds == null
           ? PlutoGridSettings.debounceMillisecondsForColumnFilter
           : debounceMilliseconds < 0
           ? 0
           : debounceMilliseconds;

  final List<PlutoFilterType>? Function({
    required PlutoColumnTypeEnum type,
    required String field,
  })?
  _userFilters;

  final PlutoFilterType? Function({
    required PlutoColumnTypeEnum type,
    required String field,
  })?
  _userResolveDefaultColumnFilter;

  final int _debounceMilliseconds;

  bool get hasUserFilter => _userFilters != null;

  List<PlutoFilterType>? filters({
    required PlutoColumnTypeEnum type,
    required String field,
  }) => hasUserFilter
      ? _userFilters!.call(type: type, field: field)
      : FilterHelper.defaultFilter(type: type);

  int get debounceMilliseconds => _debounceMilliseconds;

  PlutoFilterType? resolver<T>({
    required PlutoColumnTypeEnum type,
    required String field,
  }) {
    return filters(type: type, field: field)?.firstWhereOrNull(
          (PlutoFilterType element) => element.runtimeType == T,
        ) ??
        filters(type: type, field: field)?.firstOrNull;
  }

  PlutoFilterType? getDefaultColumnFilter(PlutoColumn column) {
    if (_userResolveDefaultColumnFilter == null) {
      return filters(type: column.type.type, field: column.field)?.firstOrNull;
    }

    final PlutoFilterType? resolvedFilter = _userResolveDefaultColumnFilter(
      type: column.type.type,
      field: column.field,
    );

    // assert(
    //   filters(
    //         type: column.type.type,
    //         field: column.field,
    //       )?.contains(resolvedFilter) ??
    //       true,
    //   ' $column don\'t have $resolvedFilter in filters. ',
    // );

    return resolvedFilter;
  }

  @override
  bool operator ==(covariant Object other) {
    return identical(this, other) ||
        other is PlutoGridColumnFilterConfig &&
            runtimeType == other.runtimeType &&
            _userFilters == other._userFilters &&
            _userResolveDefaultColumnFilter ==
                other._userResolveDefaultColumnFilter &&
            _debounceMilliseconds == other._debounceMilliseconds;
  }

  @override
  int get hashCode => Object.hash(
    _userFilters,
    _userResolveDefaultColumnFilter,
    _debounceMilliseconds,
  );
}

/// Automatically change the column width or set the mode when changing the width.
class PlutoGridColumnSizeConfig {
  const PlutoGridColumnSizeConfig({
    this.autoSizeMode = PlutoAutoSizeMode.none,
    this.resizeMode = PlutoResizeMode.normal,
    this.restoreAutoSizeAfterHideColumn = true,
    this.restoreAutoSizeAfterFrozenColumn = true,
    this.restoreAutoSizeAfterMoveColumn = true,
    this.restoreAutoSizeAfterInsertColumn = true,
    this.restoreAutoSizeAfterRemoveColumn = true,
  });

  /// Automatically change the column width.
  final PlutoAutoSizeMode autoSizeMode;

  /// This is the condition for changing the width of the column.
  final PlutoResizeMode resizeMode;

  /// [PlutoColumn.hide] Whether to apply autoSizeMode after state change.
  /// If false, autoSizeMode is not applied after the state change
  /// and the state after the change is maintained.
  final bool restoreAutoSizeAfterHideColumn;

  /// [PlutoColumn.frozen] Whether to apply autoSizeMode after state change.
  /// If false, autoSizeMode is not applied after the state change
  /// and the state after the change is maintained.
  final bool restoreAutoSizeAfterFrozenColumn;

  /// Whether to apply autoSizeMode after [PlutoColumn] is moved.
  /// If false, do not apply autoSizeMode after moving
  /// and keep the state after change.
  final bool restoreAutoSizeAfterMoveColumn;

  /// Whether to apply autoSizeMode after adding [PlutoColumn].
  /// If false, autoSizeMode is not applied after column addition
  /// and the state after change is maintained.
  final bool restoreAutoSizeAfterInsertColumn;

  /// [PlutoColumn] Whether to apply autoSizeMode after deletion.
  /// If false, autoSizeMode is not applied after deletion
  /// and the state after change is maintained.
  final bool restoreAutoSizeAfterRemoveColumn;

  PlutoGridColumnSizeConfig copyWith({
    PlutoAutoSizeMode? autoSizeMode,
    PlutoResizeMode? resizeMode,
    bool? restoreAutoSizeAfterHideColumn,
    bool? restoreAutoSizeAfterFrozenColumn,
    bool? restoreAutoSizeAfterMoveColumn,
    bool? restoreAutoSizeAfterInsertColumn,
    bool? restoreAutoSizeAfterRemoveColumn,
  }) {
    return PlutoGridColumnSizeConfig(
      autoSizeMode: autoSizeMode ?? this.autoSizeMode,
      resizeMode: resizeMode ?? this.resizeMode,
      restoreAutoSizeAfterHideColumn:
          restoreAutoSizeAfterHideColumn ?? this.restoreAutoSizeAfterHideColumn,
      restoreAutoSizeAfterFrozenColumn:
          restoreAutoSizeAfterFrozenColumn ??
          this.restoreAutoSizeAfterFrozenColumn,
      restoreAutoSizeAfterMoveColumn:
          restoreAutoSizeAfterMoveColumn ?? this.restoreAutoSizeAfterMoveColumn,
      restoreAutoSizeAfterInsertColumn:
          restoreAutoSizeAfterInsertColumn ??
          this.restoreAutoSizeAfterInsertColumn,
      restoreAutoSizeAfterRemoveColumn:
          restoreAutoSizeAfterRemoveColumn ??
          this.restoreAutoSizeAfterRemoveColumn,
    );
  }

  @override
  bool operator ==(covariant Object other) {
    return identical(this, other) ||
        other is PlutoGridColumnSizeConfig &&
            runtimeType == other.runtimeType &&
            autoSizeMode == other.autoSizeMode &&
            resizeMode == other.resizeMode &&
            restoreAutoSizeAfterHideColumn ==
                other.restoreAutoSizeAfterHideColumn &&
            restoreAutoSizeAfterFrozenColumn ==
                other.restoreAutoSizeAfterFrozenColumn &&
            restoreAutoSizeAfterMoveColumn ==
                other.restoreAutoSizeAfterMoveColumn &&
            restoreAutoSizeAfterInsertColumn ==
                other.restoreAutoSizeAfterInsertColumn &&
            restoreAutoSizeAfterRemoveColumn ==
                other.restoreAutoSizeAfterRemoveColumn;
  }

  @override
  int get hashCode => Object.hash(
    autoSizeMode,
    resizeMode,
    restoreAutoSizeAfterHideColumn,
    restoreAutoSizeAfterFrozenColumn,
    restoreAutoSizeAfterMoveColumn,
    restoreAutoSizeAfterInsertColumn,
    restoreAutoSizeAfterRemoveColumn,
  );
}

class PlutoGridLocaleText {
  // Column menu
  final String unfreezeColumn;
  final String freezeColumnToStart;
  final String freezeColumnToEnd;
  final String autoFitColumn;
  final String hideColumn;
  final String setColumns;
  final String setFilter;
  final String resetFilter;
  final String close;
  final String filter;
  final String addFilter;
  final String deleteSelectedFilter;

  // SetColumns popup
  final String setColumnsTitle;

  // Filter popup
  final String filterColumn;
  final String filterType;
  final String filterValue;
  final String filterAllColumns;
  final String filterContains;
  final String filterNotContains;
  final String filterEquals;
  final String filterNotEquals;
  final String filterStartsWith;
  final String filterEndsWith;
  final String filterGreaterThan;
  final String filterGreaterThanOrEqualTo;
  final String filterLessThan;
  final String filterLessThanOrEqualTo;
  final String filterBetween;
  final String filterFrom;
  final String filterTo;
  final String filterIsEmpty;
  final String filterIsNotEmpty;

  // Date column popup
  final String sunday;
  final String monday;
  final String tuesday;
  final String wednesday;
  final String thursday;
  final String friday;
  final String saturday;

  // Time column popup
  final String hour;
  final String minute;

  // Common
  final String loadingText;

  const PlutoGridLocaleText({
    // Column menu
    this.unfreezeColumn = 'Unfreeze',
    this.freezeColumnToStart = 'Freeze to start',
    this.freezeColumnToEnd = 'Freeze to end',
    this.autoFitColumn = 'Auto fit',
    this.hideColumn = 'Hide column',
    this.setColumns = 'Set columns',
    this.setFilter = 'Set filter',
    this.resetFilter = 'Reset filter',
    this.addFilter = 'Add',
    this.deleteSelectedFilter = 'Delete Selected',
    this.close = 'Close',
    this.filter = 'Filter',
    // SetColumns popup
    this.setColumnsTitle = 'Column title',
    // Filter popup
    this.filterColumn = 'Column',
    this.filterType = 'Type',
    this.filterValue = 'Value',
    this.filterAllColumns = 'All columns',
    this.filterContains = 'Contains',
    this.filterNotContains = 'Does not contain',
    this.filterEquals = 'Equals',
    this.filterNotEquals = 'Does not equal',
    this.filterStartsWith = 'Starts with',
    this.filterEndsWith = 'Ends with',
    this.filterGreaterThan = 'Greater than',
    this.filterGreaterThanOrEqualTo = 'Greater than or equal to',
    this.filterLessThan = 'Less than',
    this.filterLessThanOrEqualTo = 'Less than or equal to',
    this.filterBetween = 'Between',
    this.filterFrom = 'From',
    this.filterTo = 'To',
    this.filterIsNotEmpty = 'Not empty',
    this.filterIsEmpty = 'Empty',
    // Date popup
    this.sunday = 'Su',
    this.monday = 'Mo',
    this.tuesday = 'Tu',
    this.wednesday = 'We',
    this.thursday = 'Th',
    this.friday = 'Fr',
    this.saturday = 'Sa',
    // Time column popup
    this.hour = 'Hour',
    this.minute = 'Minute',
    // Common
    this.loadingText = 'Loading',
  });

  const PlutoGridLocaleText.french({
    // Column menu
    this.unfreezeColumn = 'Libérer',
    this.freezeColumnToStart = 'Figer au début',
    this.freezeColumnToEnd = 'Figer à la fin',
    this.autoFitColumn = 'Ajuster automatiquement',
    this.hideColumn = 'Cacher colonne',
    this.setColumns = 'Définir les colonnes',
    this.setFilter = 'Filtrer',
    this.resetFilter = 'Défiltrer',
    this.addFilter = 'Ajouter un filtre',
    this.deleteSelectedFilter = 'Supprimer le filtre sélectionné',
    this.close = 'Fermer',
    this.filter = 'Filtre',
    // SetColumns popup
    this.setColumnsTitle = 'Titre de colonne',
    // Filter popup
    this.filterColumn = 'Colonne',
    this.filterType = 'Type',
    this.filterValue = 'Valeur',
    this.filterAllColumns = 'Toutes colonnes',
    this.filterContains = 'Contient',
    this.filterNotContains = 'Ne contient pas',
    this.filterEquals = 'Egal',
    this.filterNotEquals = 'Différent de',
    this.filterStartsWith = 'Commence par',
    this.filterEndsWith = 'Termine par',
    this.filterGreaterThan = 'Supérieur à',
    this.filterGreaterThanOrEqualTo = 'Supérieur ou égal à',
    this.filterLessThan = 'Inférieur à',
    this.filterLessThanOrEqualTo = 'Inférieur ou égal à',
    this.filterBetween = 'Entre',
    this.filterFrom = 'De',
    this.filterTo = 'À',
    this.filterIsNotEmpty = 'Non vide',
    this.filterIsEmpty = 'Vide',
    // Date popup
    this.sunday = 'Di',
    this.monday = 'Lu',
    this.tuesday = 'Ma',
    this.wednesday = 'Me',
    this.thursday = 'Je',
    this.friday = 'Ve',
    this.saturday = 'Sa',
    // Time column popup
    this.hour = 'Heure',
    this.minute = 'Minute',
    // Common
    this.loadingText = 'Chargement',
  });

  const PlutoGridLocaleText.china({
    // Column menu
    this.unfreezeColumn = '解冻列',
    this.freezeColumnToStart = '冻结列至起点',
    this.freezeColumnToEnd = '冻结列至终点',
    this.autoFitColumn = '自动列宽',
    this.hideColumn = '隐藏列',
    this.setColumns = '设置列',
    this.setFilter = '设置过滤器',
    this.resetFilter = '重置过滤器',
    this.addFilter = '添加过滤器',
    this.deleteSelectedFilter = '删除选定的过滤器',
    this.close = '关闭',
    this.filter = '筛选',
    // SetColumns popup
    this.setColumnsTitle = '列标题',
    // Filter popup
    this.filterColumn = '列',
    this.filterType = '类型',
    this.filterValue = '值',
    this.filterAllColumns = '全部列',
    this.filterContains = '包含',
    this.filterNotContains = '不包含',
    this.filterEquals = '等于',
    this.filterNotEquals = '不等于',
    this.filterStartsWith = '开始于',
    this.filterEndsWith = '结束于',
    this.filterGreaterThan = '大于',
    this.filterGreaterThanOrEqualTo = '大于等于',
    this.filterLessThan = '小于',
    this.filterLessThanOrEqualTo = '小于等于',
    this.filterBetween = '介于',
    this.filterFrom = '从',
    this.filterTo = '到',
    this.filterIsNotEmpty = '非空',
    this.filterIsEmpty = '空',
    // Date popup
    this.sunday = '日',
    this.monday = '一',
    this.tuesday = '二',
    this.wednesday = '三',
    this.thursday = '四',
    this.friday = '五',
    this.saturday = '六',
    // Time column popup
    this.hour = '时',
    this.minute = '分',
    // Common
    this.loadingText = '加载中',
  });

  const PlutoGridLocaleText.korean({
    // Column menu
    this.unfreezeColumn = '고정 해제',
    this.freezeColumnToStart = '시작에 고정',
    this.freezeColumnToEnd = '끝에 고정',
    this.autoFitColumn = '넓이 자동 조정',
    this.hideColumn = '컬럼 숨기기',
    this.setColumns = '컬럼 설정',
    this.setFilter = '필터 설정',
    this.resetFilter = '필터 초기화',
    this.addFilter = '필터 추가',
    this.deleteSelectedFilter = '선택한 필터 삭제',
    this.close = '닫다',
    this.filter = '필터',
    // SetColumns popup
    this.setColumnsTitle = '컬럼명',
    // Filter popup
    this.filterColumn = '컬럼',
    this.filterType = '종류',
    this.filterValue = '값',
    this.filterAllColumns = '전체 컬럼',
    this.filterContains = '포함',
    this.filterNotContains = '포함하지 않음',
    this.filterEquals = '일치',
    this.filterNotEquals = '일치하지 않음',
    this.filterStartsWith = '~로 시작',
    this.filterEndsWith = '~로 끝',
    this.filterGreaterThan = '~보다 큰',
    this.filterGreaterThanOrEqualTo = '~보다 크거나 같은',
    this.filterLessThan = '~보다 작은',
    this.filterLessThanOrEqualTo = '~보다 작거나 같은',
    this.filterBetween = '사이',
    this.filterFrom = '부터',
    this.filterTo = '까지',
    this.filterIsNotEmpty = '비어있지 않음',
    this.filterIsEmpty = '비어있음',
    // Date popup
    this.sunday = '일',
    this.monday = '월',
    this.tuesday = '화',
    this.wednesday = '수',
    this.thursday = '목',
    this.friday = '금',
    this.saturday = '토',
    // Time column popup
    this.hour = '시',
    this.minute = '분',
    // Common
    this.loadingText = '로딩중',
  });

  const PlutoGridLocaleText.russian({
    // Column menu
    this.unfreezeColumn = 'Открепить',
    this.freezeColumnToStart = 'Закрепить в начале',
    this.freezeColumnToEnd = 'Закрепить в конце',
    this.autoFitColumn = 'Автоматический размер',
    this.hideColumn = 'Скрыть колонку',
    this.setColumns = 'Выбрать колонки',
    this.setFilter = 'Установить фильтр',
    this.resetFilter = 'Сбросить фильтр',
    this.addFilter = 'Добавить фильтр',
    this.deleteSelectedFilter = 'Удалить выбранный фильтр',
    this.close = 'Закрыть',
    this.filter = 'Фильтр',
    // SetColumns popup
    this.setColumnsTitle = 'Название колонки',
    // Filter popup
    this.filterColumn = 'Колонка',
    this.filterType = 'Тип',
    this.filterValue = 'Значение',
    this.filterAllColumns = 'Все колонки',
    this.filterContains = 'Содержит',
    this.filterNotContains = 'Не содержит',
    this.filterEquals = 'Равно',
    this.filterNotEquals = 'Не равно',
    this.filterStartsWith = 'Начинается с',
    this.filterEndsWith = 'Заканчивается на',
    this.filterGreaterThan = 'Больше чем',
    this.filterGreaterThanOrEqualTo = 'Больше или равно',
    this.filterLessThan = 'Меньше чем',
    this.filterLessThanOrEqualTo = 'Меньше или равно',
    this.filterBetween = 'Между',
    this.filterFrom = 'От',
    this.filterTo = 'До',
    this.filterIsEmpty = 'Пусто',
    this.filterIsNotEmpty = 'Не пусто',
    // Date popup
    this.sunday = 'Вс',
    this.monday = 'Пн',
    this.tuesday = 'Вт',
    this.wednesday = 'Ср',
    this.thursday = 'Чт',
    this.friday = 'Пт',
    this.saturday = 'Сб',
    // Time column popup
    this.hour = 'Часы',
    this.minute = 'Минуты',
    // Common
    this.loadingText = 'Загрузка',
  });

  const PlutoGridLocaleText.czech({
    // Column menu
    this.unfreezeColumn = 'Uvolnit',
    this.freezeColumnToStart = 'Ukotvit na začátek',
    this.freezeColumnToEnd = 'Ukotvit na konec',
    this.autoFitColumn = 'Autom. přizpůsobit',
    this.hideColumn = 'Skrýt sloupec',
    this.setColumns = 'Upravit sloupce',
    this.setFilter = 'Nastavit filtr',
    this.resetFilter = 'Resetovat filtr',
    this.addFilter = 'Přidat Filtr',
    this.deleteSelectedFilter = 'Smazat vybraný filtr',
    this.close = 'Zavřít',
    this.filter = 'Filtr',
    // SetColumns popup
    this.setColumnsTitle = 'Název sloupce',
    // Filter popup
    this.filterColumn = 'Sloupec',
    this.filterType = 'Typ',
    this.filterValue = 'Hodnota',
    this.filterAllColumns = 'Všechny sloupce',
    this.filterContains = 'Obsahuje',
    this.filterNotContains = 'Neobsahuje',
    this.filterEquals = 'Rovná se',
    this.filterNotEquals = 'Nerovná se',
    this.filterStartsWith = 'Začíná na',
    this.filterEndsWith = 'Končí na',
    this.filterGreaterThan = 'Větší než',
    this.filterGreaterThanOrEqualTo = 'Větší než nebo rovno',
    this.filterLessThan = 'Menší než',
    this.filterLessThanOrEqualTo = 'Menší než nebo rovno',
    this.filterBetween = 'Mezi',
    this.filterFrom = 'Od',
    this.filterTo = 'Do',
    this.filterIsNotEmpty = 'Není prázdné',
    this.filterIsEmpty = 'Je prázdné',
    // Date popup
    this.sunday = 'Ne',
    this.monday = 'Po',
    this.tuesday = 'Út',
    this.wednesday = 'St',
    this.thursday = 'Čt',
    this.friday = 'Pá',
    this.saturday = 'So',
    // Time column popup
    this.hour = 'Hodina',
    this.minute = 'Minuta',
    // Common
    this.loadingText = 'Načítání',
  });

  const PlutoGridLocaleText.brazilianPortuguese({
    // Column menu
    this.unfreezeColumn = 'Descongelar',
    this.freezeColumnToStart = 'Congelar ao início',
    this.freezeColumnToEnd = 'Congelar ao final',
    this.autoFitColumn = 'Auto Ajustar',
    this.hideColumn = 'Esconder coluna',
    this.setColumns = 'Definir colunas',
    this.setFilter = 'Definir fitros',
    this.resetFilter = 'Limpar filtros',
    this.addFilter = 'Adicionar filtro',
    this.deleteSelectedFilter = 'Excluir filtro selecionado',
    this.close = 'Fechar',
    this.filter = 'Filtro',
    // SetColumns popup
    this.setColumnsTitle = 'Título da coluna',
    // Filter popup
    this.filterColumn = 'Coluna',
    this.filterType = 'Tipo',
    this.filterValue = 'Valor',
    this.filterAllColumns = 'Todas as colunas',
    this.filterContains = 'Contenha',
    this.filterNotContains = 'Não contém',
    this.filterEquals = 'Igual',
    this.filterNotEquals = 'Diferente de',
    this.filterStartsWith = 'Inicia com',
    this.filterEndsWith = 'Termina com',
    this.filterGreaterThan = 'Maior que',
    this.filterGreaterThanOrEqualTo = 'Maior ou igual que',
    this.filterLessThan = 'Menor que',
    this.filterLessThanOrEqualTo = 'Menor ou igual que',
    this.filterBetween = 'Entre',
    this.filterFrom = 'De',
    this.filterTo = 'Até',
    this.filterIsNotEmpty = 'Não vazio',
    this.filterIsEmpty = 'Vazio',
    // Date popup
    this.sunday = 'Dom',
    this.monday = 'Seg',
    this.tuesday = 'Ter',
    this.wednesday = 'Qua',
    this.thursday = 'Qui',
    this.friday = 'Sex',
    this.saturday = 'Sab',
    // Time column popup
    this.hour = 'Hora',
    this.minute = 'Minuto',
    // Common
    this.loadingText = 'Carregando',
  });

  const PlutoGridLocaleText.spanish({
    // Column menu
    this.unfreezeColumn = 'Descongelar',
    this.freezeColumnToStart = 'Inmovilizar al principio',
    this.freezeColumnToEnd = 'Inmovilizar al final',
    this.autoFitColumn = 'Autoajuste',
    this.hideColumn = 'Ocultar columna',
    this.setColumns = 'Eligir columnas',
    this.setFilter = 'Definir fitros',
    this.resetFilter = 'Limpiar filtros',
    this.addFilter = 'Añadir filtro',
    this.deleteSelectedFilter = 'Eliminar el filtro seleccionado',
    this.close = 'Сerca',
    this.filter = 'Filtro',
    // SetColumns popup
    this.setColumnsTitle = 'Título de la columna',
    // Filter popup
    this.filterColumn = 'Columna',
    this.filterType = 'Tipo',
    this.filterValue = 'Valor',
    this.filterAllColumns = 'Todas las columnas',
    this.filterContains = 'Contenga',
    this.filterNotContains = 'No contiene',
    this.filterEquals = 'Igual',
    this.filterNotEquals = 'Diferente de',
    this.filterStartsWith = 'Empieza con',
    this.filterEndsWith = 'Termina con',
    this.filterGreaterThan = 'Más grande que',
    this.filterGreaterThanOrEqualTo = 'Más grande o igual que',
    this.filterLessThan = 'Más pequeño que',
    this.filterLessThanOrEqualTo = 'Más pequeño o igual que',
    this.filterBetween = 'Entre',
    this.filterFrom = 'Desde',
    this.filterTo = 'Hasta',
    this.filterIsNotEmpty = 'No vacío',
    this.filterIsEmpty = 'Vacío',
    // Date popup
    this.sunday = 'Dom',
    this.monday = 'Lu',
    this.tuesday = 'Ma',
    this.wednesday = 'Mi',
    this.thursday = 'Ju',
    this.friday = 'Vi',
    this.saturday = 'Sa',
    // Time column popup
    this.hour = 'Hora',
    this.minute = 'Minuto',
    // Common
    this.loadingText = 'Cargando',
  });

  const PlutoGridLocaleText.persian({
    // Column menu
    this.unfreezeColumn = 'جدا کردن',
    this.freezeColumnToStart = 'چسباندن به ابتدا',
    this.freezeColumnToEnd = 'چسباندن به انتها',
    this.autoFitColumn = 'عرض خودکار',
    this.hideColumn = 'مخفی کردن ستون',
    this.setColumns = 'تنظیم ستون ها',
    this.setFilter = 'اعمال فیلتر',
    this.resetFilter = 'ریست فیلتر',
    this.addFilter = 'فیلتر را اضافه کنید',
    this.deleteSelectedFilter = 'حذف فیلتر انتخاب شده',
    this.close = 'بستن',
    this.filter = 'فیلتر کنید',
    // SetColumns popup
    this.setColumnsTitle = 'عنوان ستون',
    // Filter popup
    this.filterColumn = 'ستون',
    this.filterType = 'نوع',
    this.filterValue = 'مقدار',
    this.filterAllColumns = 'تمام ستون ها',
    this.filterContains = 'شامل',
    this.filterNotContains = 'شامل نمی شود',
    this.filterEquals = 'برابر',
    this.filterNotEquals = 'مساوی نیست',
    this.filterStartsWith = 'شروع با',
    this.filterEndsWith = 'خاتمه با',
    this.filterGreaterThan = 'بزرگتر از',
    this.filterGreaterThanOrEqualTo = 'بزرگتر مساوی از',
    this.filterLessThan = 'کمتر از',
    this.filterLessThanOrEqualTo = 'کمتر مساوی از',
    this.filterBetween = 'بین',
    this.filterFrom = 'از',
    this.filterTo = 'تا',
    this.filterIsNotEmpty = 'پر',
    this.filterIsEmpty = 'خالی',
    // Date popup
    this.sunday = 'ی',
    this.monday = 'د',
    this.tuesday = 'س',
    this.wednesday = 'چ',
    this.thursday = 'پ',
    this.friday = 'ج',
    this.saturday = 'ش',
    // Time column popup
    this.hour = 'ساعت',
    this.minute = 'دقیقه',
    // Common
    this.loadingText = 'در حال بارگیری',
  });

  const PlutoGridLocaleText.arabic({
    // Column menu
    this.unfreezeColumn = 'إلغاء التجميد',
    this.freezeColumnToStart = 'تجميد إلى البداية',
    this.freezeColumnToEnd = 'تجميد إلى النهاية',
    this.autoFitColumn = 'تعبئة تلقائية',
    this.hideColumn = 'إخفاء العمود',
    this.setColumns = 'إدراج أعمدة',
    this.setFilter = 'فلترة',
    this.resetFilter = 'تهيئة الفلترة',
    this.addFilter = 'إضافة عامل تصفية',
    this.deleteSelectedFilter = 'حذف عامل التصفية المحدد',
    this.close = 'يغلق',
    this.filter = 'منقي',
    // SetColumns popup
    this.setColumnsTitle = 'اسم العمود',
    // Filter popup
    this.filterColumn = 'العمود',
    this.filterType = 'النوع',
    this.filterValue = 'القيمة',
    this.filterAllColumns = 'كل الأعمدة',
    this.filterContains = 'يحتوي',
    this.filterNotContains = 'لا يحتوي',
    this.filterEquals = 'يساوي',
    this.filterNotEquals = 'لا يساوي',
    this.filterStartsWith = 'يبدأ بـ',
    this.filterEndsWith = 'ينتهي بـ',
    this.filterGreaterThan = 'أكبر من',
    this.filterGreaterThanOrEqualTo = 'أكبر من أو يساوي',
    this.filterLessThan = 'اصغر من',
    this.filterLessThanOrEqualTo = 'أصغر من أو يساوي',
    this.filterBetween = 'بين',
    this.filterFrom = 'من',
    this.filterTo = 'إلى',
    this.filterIsNotEmpty = 'غير فارغ',
    this.filterIsEmpty = 'فارغ',
    // Date popup
    this.sunday = 'أح',
    this.monday = 'إث',
    this.tuesday = 'ثل',
    this.wednesday = 'أر',
    this.thursday = 'خم',
    this.friday = 'جم',
    this.saturday = 'سب',
    // Time column popup
    this.hour = 'ساعة',
    this.minute = 'دقيقي',
    // Common
    this.loadingText = 'جاري التحميل',
  });

  const PlutoGridLocaleText.norway({
    // Column menu
    this.unfreezeColumn = 'Løsne',
    this.freezeColumnToStart = 'Fest til start',
    this.freezeColumnToEnd = 'Fest til slutt',
    this.autoFitColumn = 'Auto-juster',
    this.hideColumn = 'Gjem kolonne',
    this.setColumns = 'Sett kolonner',
    this.setFilter = 'Sett filter',
    this.resetFilter = 'Tilbakestill filter',
    this.addFilter = 'Legg til filter',
    this.deleteSelectedFilter = 'Slett valgt filter',
    this.close = 'Lukk',
    this.filter = 'Filter',
    // SetColumns popup
    this.setColumnsTitle = 'Kolonnetittel',
    // Filter popup
    this.filterColumn = 'Kolonne',
    this.filterType = 'Type',
    this.filterValue = 'Verdi',
    this.filterAllColumns = 'Alle kolonner',
    this.filterContains = 'Inneholder',
    this.filterNotContains = 'Inneholder ikke',
    this.filterEquals = 'Er lik',
    this.filterNotEquals = 'Er ikke lik',
    this.filterStartsWith = 'Starter men',
    this.filterEndsWith = 'Ender med',
    this.filterGreaterThan = 'Større enn',
    this.filterGreaterThanOrEqualTo = 'Større enn eller lik',
    this.filterLessThan = 'Mindre enn',
    this.filterLessThanOrEqualTo = 'Mindre enn eller lik',
    this.filterBetween = 'Mellom',
    this.filterFrom = 'Fra',
    this.filterTo = 'Til',
    this.filterIsNotEmpty = 'Ikke tom',
    this.filterIsEmpty = 'Tom',
    // Date popup
    this.sunday = 'Søn',
    this.monday = 'Man',
    this.tuesday = 'Tir',
    this.wednesday = 'Ons',
    this.thursday = 'Tor',
    this.friday = 'Frr',
    this.saturday = 'Lør',
    // Time column popup
    this.hour = 'Time',
    this.minute = 'Minutt',
    // Common
    this.loadingText = 'Laster',
  });

  const PlutoGridLocaleText.german({
    // Column menu
    this.unfreezeColumn = 'Spalte lösen',
    this.freezeColumnToStart = 'An den Anfang pinnen',
    this.freezeColumnToEnd = 'Ans Ende pinnen',
    this.autoFitColumn = 'Auto fit',
    this.hideColumn = 'Spalte verstecken',
    this.setColumns = 'Spalten auswählen',
    this.setFilter = 'Filter anwenden',
    this.resetFilter = 'Filter zurücksetzen',
    this.addFilter = 'Filter hinzufügen',
    this.deleteSelectedFilter = 'Ausgewählten Filter löschen',
    this.close = 'Schließen',
    this.filter = 'Filter',
    // SetColumns popup
    this.setColumnsTitle = 'Spaltentitel',
    // Filter popup
    this.filterColumn = 'Spalte',
    this.filterType = 'Typ',
    this.filterValue = 'Wert',
    this.filterAllColumns = 'Alle Spalten',
    this.filterContains = 'Beinhaltet',
    this.filterNotContains = 'Beinhaltet nicht',
    this.filterEquals = 'Ist gleich',
    this.filterNotEquals = 'Ist nicht gleich',
    this.filterStartsWith = 'Started mit',
    this.filterEndsWith = 'Endet mit',
    this.filterGreaterThan = 'Größer als',
    this.filterGreaterThanOrEqualTo = 'Größer als oder gleich',
    this.filterLessThan = 'Kleiner als',
    this.filterLessThanOrEqualTo = 'Kleiner als oder gleich',
    this.filterBetween = 'Zwischen',
    this.filterFrom = 'Von',
    this.filterTo = 'Bis',
    this.filterIsNotEmpty = 'Nicht leer',
    this.filterIsEmpty = 'Leer',
    // Date popup
    this.sunday = 'So',
    this.monday = 'Mo',
    this.tuesday = 'Di',
    this.wednesday = 'Mi',
    this.thursday = 'Do',
    this.friday = 'Fr',
    this.saturday = 'Sa',
    // Time column popup
    this.hour = 'Stunde',
    this.minute = 'Minute',
    // Common
    this.loadingText = 'Lädt',
  });

  const PlutoGridLocaleText.turkish({
    // Column menu
    this.unfreezeColumn = 'Sütunu serbest bırak',
    this.freezeColumnToStart = 'Başa sabitle',
    this.freezeColumnToEnd = 'Sona sabitle',
    this.autoFitColumn = 'Otomatik genişlik',
    this.hideColumn = 'Sütunu gizle',
    this.setColumns = 'Sütunları seç',
    this.setFilter = 'Filtre uygula',
    this.resetFilter = 'Filtreyi sıfırla',
    this.addFilter = 'Filtre ekle',
    this.deleteSelectedFilter = 'Seçilen Filtreyi sil',
    this.close = 'Kapalı',
    this.filter = 'Filtre',
    // SetColumns popup
    this.setColumnsTitle = 'Sütun başlıkları',
    // Filter popup
    this.filterColumn = 'Sütun',
    this.filterType = 'Tip',
    this.filterValue = 'Değer',
    this.filterAllColumns = 'Tüm sütunlar',
    this.filterContains = 'İçerir',
    this.filterNotContains = 'İçermez',
    this.filterEquals = 'Eşittir',
    this.filterNotEquals = 'Eşit değildir',
    this.filterStartsWith = 'Başlar',
    this.filterEndsWith = 'Biter',
    this.filterGreaterThan = 'Büyüktür',
    this.filterGreaterThanOrEqualTo = 'Büyük veya eşittir',
    this.filterLessThan = 'Küçüktür',
    this.filterLessThanOrEqualTo = 'Küçük veya eşittir',
    this.filterBetween = 'Arasında',
    this.filterFrom = 'Başlangıç',
    this.filterTo = 'Bitiş',
    this.filterIsNotEmpty = 'Boş değil',
    this.filterIsEmpty = 'Boş',
    // Date popup
    this.sunday = 'Paz',
    this.monday = 'Pzt',
    this.tuesday = 'Sal',
    this.wednesday = 'Çar',
    this.thursday = 'Per',
    this.friday = 'Cum',
    this.saturday = 'Cmt',
    // Time column popup
    this.hour = 'Saat',
    this.minute = 'Dakika',
    // Common
    this.loadingText = 'Yükleniyor',
  });

  const PlutoGridLocaleText.japanese({
    // Column menu
    this.unfreezeColumn = '列の固定を解除する',
    this.freezeColumnToStart = '列を最初に固定する',
    this.freezeColumnToEnd = '列を最後に固定する',
    this.autoFitColumn = '列幅の自動修正',
    this.hideColumn = '列を非表示にする',
    this.setColumns = '列の表示設定',
    this.setFilter = 'フィルタの作成',
    this.resetFilter = 'フィルタの削除',
    this.addFilter = 'フィルターを追加',
    this.deleteSelectedFilter = '選択したフィルターを削除する',
    this.close = '近い',
    this.filter = 'フィルター',
    // SetColumns popup
    this.setColumnsTitle = '列のタイトル',
    // Filter popup
    this.filterColumn = '列',
    this.filterType = '種類',
    this.filterValue = '値',
    this.filterAllColumns = '全列',
    this.filterContains = '含む',
    this.filterNotContains = '含まない',
    this.filterEquals = '等しい',
    this.filterNotEquals = '等しくない',
    this.filterStartsWith = '指定の値で始まる',
    this.filterEndsWith = '指定の値で終わる',
    this.filterGreaterThan = 'より大きい',
    this.filterGreaterThanOrEqualTo = '以上',
    this.filterLessThan = '未満',
    this.filterLessThanOrEqualTo = '以下',
    this.filterBetween = '範囲内',
    this.filterFrom = 'から',
    this.filterTo = 'まで',
    this.filterIsNotEmpty = '空でない',
    this.filterIsEmpty = '空',
    // Date popup
    this.sunday = '日',
    this.monday = '月',
    this.tuesday = '火',
    this.wednesday = '水',
    this.thursday = '木',
    this.friday = '金',
    this.saturday = '土',
    // Time column popup
    this.hour = '時間',
    this.minute = '分',
    // Common
    this.loadingText = 'にゃ〜',
  });

  @override
  bool operator ==(covariant Object other) {
    return identical(this, other) ||
        other is PlutoGridLocaleText &&
            runtimeType == other.runtimeType &&
            unfreezeColumn == other.unfreezeColumn &&
            freezeColumnToStart == other.freezeColumnToStart &&
            freezeColumnToEnd == other.freezeColumnToEnd &&
            autoFitColumn == other.autoFitColumn &&
            hideColumn == other.hideColumn &&
            setColumns == other.setColumns &&
            setFilter == other.setFilter &&
            resetFilter == other.resetFilter &&
            addFilter == other.addFilter &&
            deleteSelectedFilter == other.deleteSelectedFilter &&
            close == other.close &&
            filter == other.filter &&
            setColumnsTitle == other.setColumnsTitle &&
            filterColumn == other.filterColumn &&
            filterType == other.filterType &&
            filterValue == other.filterValue &&
            filterAllColumns == other.filterAllColumns &&
            filterContains == other.filterContains &&
            filterEquals == other.filterEquals &&
            filterStartsWith == other.filterStartsWith &&
            filterEndsWith == other.filterEndsWith &&
            filterGreaterThan == other.filterGreaterThan &&
            filterGreaterThanOrEqualTo == other.filterGreaterThanOrEqualTo &&
            filterLessThan == other.filterLessThan &&
            filterLessThanOrEqualTo == other.filterLessThanOrEqualTo &&
            sunday == other.sunday &&
            monday == other.monday &&
            tuesday == other.tuesday &&
            wednesday == other.wednesday &&
            thursday == other.thursday &&
            friday == other.friday &&
            saturday == other.saturday &&
            hour == other.hour &&
            minute == other.minute &&
            loadingText == other.loadingText;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    unfreezeColumn,
    freezeColumnToStart,
    freezeColumnToEnd,
    autoFitColumn,
    hideColumn,
    setColumns,
    setFilter,
    resetFilter,
    addFilter,
    deleteSelectedFilter,
    close,
    filter,
    setColumnsTitle,
    filterColumn,
    filterType,
    filterValue,
    filterAllColumns,
    filterContains,
    filterEquals,
    filterStartsWith,
    filterEndsWith,
    filterGreaterThan,
    filterGreaterThanOrEqualTo,
    filterLessThan,
    filterLessThanOrEqualTo,
    sunday,
    monday,
    tuesday,
    wednesday,
    thursday,
    friday,
    saturday,
    hour,
    minute,
    loadingText,
  ]);
}

enum PlutoGridRowSelectionCheckBoxBehavior {
  /// Selecting a row does nothing to its checkbox
  none,

  /// Automatically enables the checkbox of the selected rows
  checkRow,

  /// Automatically toggles the checkbox of the selected rows
  toggleCheckRow,

  /// Automatically enabels the checkbox of a selected row (if another row is checked via select, the previous one is unchecked)
  singleRowCheck,

  /// Automatically toggles the checkbox of a selected row (if another row is checked via select, the previous one is unchecked)
  toggleSingleRowCheck,
}

/// Behavior of the Enter key when a cell is selected.
enum PlutoGridEnterKeyAction {
  /// When the Enter key is pressed, the cell is changed to the edit state,
  /// or if it is already in the edit state, it moves to the cell below.
  editingAndMoveDown,

  /// When the Enter key is pressed, the cell is changed to the edit state,
  /// or if it is already in the edit state, it moves to the right cell.
  editingAndMoveRight,

  /// Pressing the Enter key toggles the editing status.
  toggleEditing,

  /// Pressing the Enter key does nothing.
  none;

  bool get isEditingAndMoveDown =>
      this == PlutoGridEnterKeyAction.editingAndMoveDown;

  bool get isEditingAndMoveRight =>
      this == PlutoGridEnterKeyAction.editingAndMoveRight;

  bool get isToggleEditing => this == PlutoGridEnterKeyAction.toggleEditing;

  bool get isNone => this == PlutoGridEnterKeyAction.none;
}

/// Tab key action type.
enum PlutoGridTabKeyAction {
  /// {@template pluto_grid_tab_key_action_normal}
  /// Tab or Shift Tab key moves when reaching the edge no longer moves.
  /// {@endtemplate}
  normal,

  /// {@template pluto_grid_tab_key_action_moveToNextOnEdge}
  /// Tab or Shift Tab key to continue moving to the next or previous row
  /// of cells when the edge is reached.
  /// {@endtemplate}
  moveToNextOnEdge;

  bool get isNormal => this == PlutoGridTabKeyAction.normal;

  bool get isMoveToNextOnEdge => this == PlutoGridTabKeyAction.moveToNextOnEdge;
}
