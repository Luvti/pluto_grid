import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart'
    show
        EagerGestureRecognizer,
        GestureBinding,
        PointerDeviceKind,
        PointerScrollEvent,
        PointerSignalEvent,
        computePanSlop,
        kDoubleTapMinTime,
        kDoubleTapSlop,
        kDoubleTapTimeout,
        kPrimaryButton;
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:material_ui/material_ui.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';

import 'package:pluto_grid_plus/src/helper/platform_helper.dart';
import 'package:pluto_grid_plus/src/ui/miscellaneous/pluto_visibility_layout.dart';

/// Geometry published by a resize handle for the grid-level guide overlay.
class PlutoColumnResizeIndicatorData {
  final Object source;

  final PlutoColumn column;

  final PlutoColumnResizeIndicatorMode mode;

  final double x;

  const PlutoColumnResizeIndicatorData({
    required this.source,
    required this.column,
    required this.mode,
    required this.x,
  });
}

/// Shows or hides the grid-level resize guide owned by [source].
///
/// Associating every notification with its source prevents a stale handle
/// from hiding the guide that a newer hovered handle has already shown.
class PlutoColumnResizeIndicatorNotification extends Notification {
  final PlutoColumnResizeIndicatorData? data;

  final Object source;

  PlutoColumnResizeIndicatorNotification.show({
    required PlutoColumnResizeIndicatorData this.data,
  }) : source = data.source;

  PlutoColumnResizeIndicatorNotification.hide({
    required this.source,
  }) : data = null;
}

enum PlutoColumnResizeHandleSide {
  start,
  end,
  center,
}

/// One half of an invisible interaction target centered on a column boundary.
///
/// It supports hover feedback, drag-to-resize, and double-tap auto-fit without
/// requiring the painted divider itself to be wide.
class PlutoColumnResizeHandle extends StatefulWidget {
  final PlutoGridStateManager stateManager;

  final PlutoColumn column;

  /// The directional edge of this half-handle that touches the boundary.
  ///
  /// A column paints the [PlutoColumnResizeHandleSide.end] half while its next
  /// visible sibling paints the [PlutoColumnResizeHandleSide.start] half for
  /// the same boundary. Together they form one centered hit target without
  /// relying on hit testing outside either column's bounds.
  final PlutoColumnResizeHandleSide side;

  final bool forwardVerticalScroll;

  /// Lets rows behind a persistent body handle keep receiving mouse hover.
  /// Pointer gestures remain owned by the resize handle.
  final bool preserveRowHover;

  const PlutoColumnResizeHandle({
    required this.stateManager,
    required this.column,
    this.side = PlutoColumnResizeHandleSide.end,
    this.forwardVerticalScroll = false,
    this.preserveRowHover = false,
    super.key,
  });

  static bool usesCellHandle(
    PlutoGridStateManager stateManager,
    PlutoColumn column,
  ) {
    return !PlatformHelper.isDesktop ||
        column.resolveColumnResizeIndicatorMode(stateManager.style) ==
            PlutoColumnResizeIndicatorMode.cell;
  }

  @override
  State<PlutoColumnResizeHandle> createState() =>
      _PlutoColumnResizeHandleState();
}

/// Supplies the outer half of the final column boundary's hit target.
///
/// Internal boundaries receive their second half from the next column. The
/// final boundary has no sibling, so a small gutter keeps the hit area centered
/// without widening the column content itself.
class PlutoColumnResizeGutter extends StatelessWidget
    implements PlutoVisibilityLayoutChild {
  static const ValueKey<String> layoutId = ValueKey<String>(
    'TrailingColumnResizeGutter',
  );

  final PlutoGridStateManager stateManager;

  final PlutoColumn column;

  final double boundaryPosition;

  final Key handleKey;

  const PlutoColumnResizeGutter({
    required this.stateManager,
    required this.column,
    required this.boundaryPosition,
    required this.handleKey,
    super.key,
  });

  @override
  double get width => stateManager.style.columnResizeHandleWidth / 2;

  @override
  double get startPosition => boundaryPosition;

  @override
  bool get keepAlive => true;

  @override
  Widget build(BuildContext context) {
    return PlutoColumnResizeHandle(
      key: handleKey,
      stateManager: stateManager,
      column: column,
      side: PlutoColumnResizeHandleSide.start,
    );
  }
}

class _PlutoColumnResizeHandleState extends State<PlutoColumnResizeHandle> {
  static final Expando<_ResizeTapState> _tapStates = Expando<_ResizeTapState>(
    'columnResizeTapState',
  );

  late Offset _columnRightPosition;

  bool _isHovered = false;

  bool _isPointerInside = false;

  bool _showResizeCursor = false;

  bool _isDragging = false;

  bool _isPointMoving = false;

  bool _indicatorUpdateScheduled = false;

  bool _isPrimaryPointer = false;

  /// Whether the pointer that went down may resize. A mouse must rest on the
  /// boundary until the resize cursor shows; touch has no hover and resizes
  /// at once.
  bool _isArmed = false;

  double _dragSlopSquared = 0;

  Timer? _hoverDelayTimer;

  Timer? _cursorDelayTimer;

  _ResizeTapState get _tapState =>
      _tapStates[widget.column] ??= _ResizeTapState();

  bool get _isActive => _isHovered || _isDragging;

  PlutoColumnResizeIndicatorMode get _indicatorMode =>
      widget.column.resolveColumnResizeIndicatorMode(
        widget.stateManager.style,
      );

  void _setHovered(bool value) {
    if (_isHovered == value) {
      return;
    }

    setState(() {
      _isHovered = value;
    });

    _syncOverlayIndicator();
  }

  void _handleEnter() {
    _isPointerInside = true;
    _hoverDelayTimer?.cancel();
    _cursorDelayTimer?.cancel();

    final PlutoGridStyleConfig style = widget.stateManager.style;
    final Duration indicatorDelay =
        widget.stateManager.style.columnResizeIndicatorHoverDelay;
    final Duration cursorDelay = style.columnResizeCursorDelay;

    if (indicatorDelay <= Duration.zero) {
      _setHovered(true);
    } else {
      _scheduleHover(indicatorDelay);
    }

    if (cursorDelay <= Duration.zero) {
      _setResizeCursorVisible(true);
    } else {
      _scheduleCursor(cursorDelay);
    }
  }

  /// Whether the grid scrolls right now. A boundary that slides under a
  /// resting pointer must not turn into a resize target mid-scroll.
  bool get _isGridScrolling {
    final PlutoGridScrollController scroll = widget.stateManager.scroll;
    for (final ScrollController? controller in <ScrollController?>[
      scroll.bodyRowsHorizontal,
      scroll.bodyRowsVertical,
    ]) {
      if (controller != null &&
          controller.hasClients &&
          controller.position.isScrollingNotifier.value) {
        return true;
      }
    }
    return false;
  }

  /// Runs [onDwell] once the pointer has rested on this boundary for [delay].
  /// With [PlutoGridStyleConfig.columnResizeRequiresDwell], scrolling or a
  /// boundary that moved under the pointer (wheel ticks do not keep the
  /// scroll activity running) starts the dwell again.
  Timer _dwell(Duration delay, VoidCallback onDwell, void Function() restart) {
    final double? startX = _resolveGlobalBoundaryX();
    return Timer(delay, () {
      if (!mounted || !_isPointerInside) {
        return;
      }
      if (widget.stateManager.style.columnResizeRequiresDwell &&
          (_isGridScrolling || _resolveGlobalBoundaryX() != startX)) {
        restart();
        return;
      }
      onDwell();
    });
  }

  void _scheduleHover(Duration delay) {
    _hoverDelayTimer?.cancel();
    _hoverDelayTimer = _dwell(
      delay,
      () => _setHovered(true),
      () => _scheduleHover(delay),
    );
  }

  void _scheduleCursor(Duration delay) {
    _cursorDelayTimer?.cancel();
    _cursorDelayTimer = _dwell(
      delay,
      () => _setResizeCursorVisible(true),
      () => _scheduleCursor(delay),
    );
  }

  void _handleExit() {
    _isPointerInside = false;
    _hoverDelayTimer?.cancel();
    _cursorDelayTimer?.cancel();
    _setHovered(false);
    _setResizeCursorVisible(false);
  }

  void _setResizeCursorVisible(bool value) {
    if (_showResizeCursor == value) {
      return;
    }

    setState(() {
      _showResizeCursor = value;
    });
  }

  void _handlePointerDown(PointerDownEvent event) {
    // A mouse that has not rested on the boundary yet passes the press on to
    // the cells, so a click or a drag that starts on a boundary is not taken
    // for a resize.
    _isArmed =
        !widget.stateManager.style.columnResizeRequiresDwell ||
        event.kind != PointerDeviceKind.mouse ||
        _showResizeCursor ||
        _isDragging;
    if (!_isArmed) {
      return;
    }
    _columnRightPosition = event.position;
    _isPointMoving = false;
    _isPrimaryPointer = event.buttons & kPrimaryButton != 0;
    final double dragSlop = computePanSlop(
      event.kind,
      MediaQuery.gestureSettingsOf(context),
    );
    _dragSlopSquared = dragSlop * dragSlop;
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_isArmed) {
      return;
    }
    _isPointMoving |=
        (_columnRightPosition - event.position).distanceSquared >
        _dragSlopSquared;

    if (!_isPointMoving) {
      return;
    }

    if (!_isDragging) {
      _hoverDelayTimer?.cancel();
      _cursorDelayTimer?.cancel();

      setState(() {
        _isDragging = true;
        _isHovered = _isPointerInside;
        _showResizeCursor = true;
      });
      _syncOverlayIndicator();
    }

    final double moveOffset = event.position.dx - _columnRightPosition.dx;

    widget.stateManager.resizeColumn(
      widget.column,
      widget.stateManager.isLTR ? moveOffset : -moveOffset,
    );

    _columnRightPosition = event.position;
    _scheduleOverlayIndicatorUpdate();
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (!widget.forwardVerticalScroll || event is! PointerScrollEvent) {
      return;
    }
    // Shift+wheel and sideways wheels scroll horizontally; leave them to the
    // body's horizontal scroll view instead of turning them vertical.
    final bool flipsAxes =
        event.kind == PointerDeviceKind.mouse &&
        HardwareKeyboard.instance.logicalKeysPressed.any(
          ScrollConfiguration.of(context).pointerAxisModifiers.contains,
        );
    if (flipsAxes || event.scrollDelta.dx.abs() > event.scrollDelta.dy.abs()) {
      return;
    }
    final ScrollController? verticalScroll =
        widget.stateManager.scroll.bodyRowsVertical;
    if (verticalScroll?.hasClients != true || event.scrollDelta.dy == 0) {
      return;
    }
    final ScrollPosition position = verticalScroll!.position;
    final double offset = (position.pixels + event.scrollDelta.dy).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    // Hover-transparent handles also hit the scrollable below them. Resolve
    // the signal once so both listeners do not apply the same wheel delta.
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => verticalScroll.jumpTo(offset),
    );
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (!_isArmed) {
      return;
    }
    _isArmed = false;
    final bool wasPointMoving = _isPointMoving;

    if (_isPointMoving) {
      widget.stateManager.updateCorrectScrollOffset();
    }

    if (!wasPointMoving && _isPrimaryPointer) {
      _handleTap(event);
    }

    _isPrimaryPointer = false;
    _finishDragging();
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _isArmed = false;
    _isPrimaryPointer = false;
    _finishDragging();
  }

  void _handleTap(PointerUpEvent event) {
    // Detect the double tap from raw pointer events so the same hit target can
    // start a drag immediately without competing gesture-arena recognizers.
    final _ResizeTapState tapState = _tapState;
    final Duration? lastTapTime = tapState.lastTapTime;
    final Offset? lastTapPosition = tapState.lastTapPosition;
    final Duration? elapsed = lastTapTime == null
        ? null
        : event.timeStamp - lastTapTime;
    final bool isDoubleTap =
        elapsed != null &&
        elapsed >= kDoubleTapMinTime &&
        elapsed <= kDoubleTapTimeout &&
        lastTapPosition != null &&
        (event.position - lastTapPosition).distance <= kDoubleTapSlop;

    if (isDoubleTap) {
      tapState
        ..lastTapTime = null
        ..lastTapPosition = null;
      _handleDoubleTap();
      return;
    }

    tapState
      ..lastTapTime = event.timeStamp
      ..lastTapPosition = event.position;
  }

  void _handleDoubleTap() {
    widget.stateManager.autoFitColumn(context, widget.column);
    widget.stateManager.updateCorrectScrollOffset();
    _scheduleOverlayIndicatorUpdate();
  }

  void _finishDragging() {
    _isPointMoving = false;

    if (!mounted || !_isDragging) {
      return;
    }

    setState(() {
      _isDragging = false;
      _isHovered = _isPointerInside;
      _showResizeCursor = _isPointerInside;
    });

    _syncOverlayIndicator();
  }

  double? _resolveGlobalBoundaryX() {
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;

    if (renderBox == null || !renderBox.hasSize) {
      return null;
    }

    if (widget.side == PlutoColumnResizeHandleSide.center) {
      return renderBox.localToGlobal(Offset(renderBox.size.width / 2, 0)).dx;
    }

    final bool boundaryAtStart =
        widget.side == PlutoColumnResizeHandleSide.start;
    final bool useLeftEdge = boundaryAtStart
        ? widget.stateManager.isLTR
        : widget.stateManager.isRTL;
    final Offset boundary = useLeftEdge
        ? Offset.zero
        : Offset(renderBox.size.width, 0);

    return renderBox.localToGlobal(boundary).dx;
  }

  void _syncOverlayIndicator() {
    final PlutoColumnResizeIndicatorMode mode = _indicatorMode;

    if (mode == PlutoColumnResizeIndicatorMode.cell) {
      PlutoColumnResizeIndicatorNotification.hide(source: this).dispatch(
        context,
      );
      return;
    }

    if (!_isActive) {
      PlutoColumnResizeIndicatorNotification.hide(source: this).dispatch(
        context,
      );
      return;
    }

    final double? globalX = _resolveGlobalBoundaryX();

    if (globalX == null) {
      return;
    }

    PlutoColumnResizeIndicatorNotification.show(
      data: PlutoColumnResizeIndicatorData(
        source: this,
        column: widget.column,
        mode: mode,
        x: globalX,
      ),
    ).dispatch(context);
  }

  void _scheduleOverlayIndicatorUpdate() {
    if (_indicatorMode == PlutoColumnResizeIndicatorMode.cell ||
        _indicatorUpdateScheduled) {
      return;
    }

    _indicatorUpdateScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _indicatorUpdateScheduled = false;

      if (mounted) {
        _syncOverlayIndicator();
      }
    });
  }

  @override
  void deactivate() {
    _hoverDelayTimer?.cancel();
    _cursorDelayTimer?.cancel();

    if (_indicatorMode != PlutoColumnResizeIndicatorMode.cell && _isActive) {
      PlutoColumnResizeIndicatorNotification.hide(source: this).dispatch(
        context,
      );
    }

    super.deactivate();
  }

  @override
  void dispose() {
    _hoverDelayTimer?.cancel();
    _cursorDelayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLTR = widget.stateManager.isLTR;
    final bool showLocalIndicator =
        _indicatorMode == PlutoColumnResizeIndicatorMode.cell && _isActive;
    final AlignmentGeometry indicatorAlignment;
    final double directionalTranslation;
    switch (widget.side) {
      case PlutoColumnResizeHandleSide.start:
        indicatorAlignment = AlignmentDirectional.centerStart;
        directionalTranslation = -0.5;
      case PlutoColumnResizeHandleSide.end:
        indicatorAlignment = AlignmentDirectional.centerEnd;
        directionalTranslation = 0.5;
      case PlutoColumnResizeHandleSide.center:
        indicatorAlignment = AlignmentDirectional.center;
        directionalTranslation = 0;
    }

    Widget handle = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      onPointerSignal: _handlePointerSignal,
      child: Align(
        alignment: indicatorAlignment,
        child: FractionalTranslation(
          translation: Offset(
            isLTR ? directionalTranslation : -directionalTranslation,
            0,
          ),
          child: AnimatedContainer(
            key: const ValueKey<String>('ColumnResizeHandleIndicator'),
            duration: widget
                .stateManager
                .style
                .columnResizeIndicatorAnimationDuration,
            curve: Curves.easeOut,
            width: showLocalIndicator
                ? widget.stateManager.style.columnResizeIndicatorWidth
                : 0,
            color: widget.stateManager.style.columnResizeIndicatorColor,
          ),
        ),
      ),
    );

    if (widget.preserveRowHover) {
      // Passing hover through also exposes the cells to pointer hit testing.
      // Claim their gestures before a boundary tap can select/edit a cell or
      // trigger an action in its renderer. Raw resize events still reach us.
      handle = RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        // Until the pointer has rested on the boundary, presses reach the cells.
        gestures:
            !widget.stateManager.style.columnResizeRequiresDwell ||
                _showResizeCursor ||
                _isDragging
            ? <Type, GestureRecognizerFactory>{
                EagerGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      EagerGestureRecognizer
                    >(EagerGestureRecognizer.new, (_) {}),
              }
            : const <Type, GestureRecognizerFactory>{},
        child: handle,
      );
    }

    return MouseRegion(
      opaque: !widget.preserveRowHover,
      cursor: _showResizeCursor
          ? SystemMouseCursors.resizeLeftRight
          : MouseCursor.defer,
      onEnter: (_) => _handleEnter(),
      onExit: (_) => _handleExit(),
      child: handle,
    );
  }
}

/// Keeps one persistent resize hit target per column boundary instead of
/// recreating the same target in every virtualized row.
///
/// Columns using [PlutoColumnResizeIndicatorMode.cell] retain their per-cell
/// handles because their indicator is intentionally limited to one row.
class PlutoBodyColumnResizeHandles extends StatefulWidget {
  final PlutoGridStateManager stateManager;

  final List<PlutoColumn> columns;

  final bool showTrailingResizeGutter;

  const PlutoBodyColumnResizeHandles({
    required this.stateManager,
    required this.columns,
    this.showTrailingResizeGutter = false,
    super.key,
  });

  @override
  State<PlutoBodyColumnResizeHandles> createState() =>
      _PlutoBodyColumnResizeHandlesState();
}

class _PlutoBodyColumnResizeHandlesState
    extends State<PlutoBodyColumnResizeHandles> {
  @override
  void initState() {
    super.initState();
    widget.stateManager.resizingChangeNotifier.addListener(_handleResize);
  }

  @override
  void didUpdateWidget(PlutoBodyColumnResizeHandles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stateManager != widget.stateManager) {
      oldWidget.stateManager.resizingChangeNotifier.removeListener(
        _handleResize,
      );
      widget.stateManager.resizingChangeNotifier.addListener(_handleResize);
    }
  }

  @override
  void dispose() {
    widget.stateManager.resizingChangeNotifier.removeListener(_handleResize);
    super.dispose();
  }

  void _handleResize() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final PlutoGridStateManager stateManager = widget.stateManager;
    final List<PlutoColumn> columns = widget.columns;
    if (stateManager.columnsResizeMode.isNone || columns.isEmpty) {
      return const SizedBox.shrink();
    }

    final double handleWidth = stateManager.style.columnResizeHandleWidth;
    final double columnsWidth = columns.fold<double>(
      0,
      (double width, PlutoColumn column) => width + column.width,
    );
    final double trailingGutterWidth =
        widget.showTrailingResizeGutter && columns.last.enableDropToResize
        ? handleWidth / 2
        : 0;
    final double contentWidth = columnsWidth + trailingGutterWidth;
    double boundaryPosition = 0;
    final List<Widget> handles = <Widget>[];

    for (final PlutoColumn column in columns) {
      boundaryPosition += column.width;
      if (!column.enableDropToResize ||
          PlutoColumnResizeHandle.usesCellHandle(stateManager, column)) {
        continue;
      }

      final bool hasOuterHalf =
          column != columns.last || widget.showTrailingResizeGutter;
      final double effectiveHandleWidth = hasOuterHalf
          ? handleWidth
          : handleWidth / 2;
      handles.add(
        Positioned.directional(
          textDirection: stateManager.textDirection,
          top: 0,
          bottom: 0,
          start: boundaryPosition - handleWidth / 2,
          width: effectiveHandleWidth,
          child: PlutoColumnResizeHandle(
            key: ValueKey<String>('body_resize_handle_${column.field}'),
            stateManager: stateManager,
            column: column,
            side: hasOuterHalf
                ? PlutoColumnResizeHandleSide.center
                : PlutoColumnResizeHandleSide.end,
            forwardVerticalScroll: true,
            preserveRowHover: true,
          ),
        ),
      );
    }

    if (handles.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: contentWidth,
      child: Stack(
        clipBehavior: Clip.none,
        children: handles,
      ),
    );
  }
}

class _ResizeTapState {
  Duration? lastTapTime;

  Offset? lastTapPosition;
}

/// Paints a single resize guide above virtualized grid rows.
///
/// Keeping the guide at grid level avoids rebuilding or painting one active
/// segment in every visible cell.
class PlutoColumnResizeIndicatorOverlay extends StatefulWidget {
  final PlutoGridStateManager stateManager;

  final ValueListenable<PlutoColumnResizeIndicatorData?> notifier;

  const PlutoColumnResizeIndicatorOverlay({
    required this.stateManager,
    required this.notifier,
    super.key,
  });

  @override
  State<PlutoColumnResizeIndicatorOverlay> createState() =>
      _PlutoColumnResizeIndicatorOverlayState();
}

class _PlutoColumnResizeIndicatorOverlayState
    extends State<PlutoColumnResizeIndicatorOverlay> {
  PlutoColumnResizeIndicatorData? _data;

  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _data = widget.notifier.value;
    _visible = _data != null;
    widget.notifier.addListener(_handleChanged);
  }

  @override
  void didUpdateWidget(PlutoColumnResizeIndicatorOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.notifier != widget.notifier) {
      oldWidget.notifier.removeListener(_handleChanged);
      widget.notifier.addListener(_handleChanged);
      _handleChanged();
    }
  }

  @override
  void dispose() {
    widget.notifier.removeListener(_handleChanged);
    super.dispose();
  }

  void _handleChanged() {
    final PlutoColumnResizeIndicatorData? next = widget.notifier.value;

    if (next != null) {
      _data = next;
    }

    if (mounted) {
      setState(() {
        _visible = next != null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final PlutoColumnResizeIndicatorData? data = _data;

    if (data == null) {
      return const SizedBox.expand();
    }

    final _ResizeIndicatorGeometry geometry = _resolveGeometry(data);
    final _ResizeIndicatorGeometry? footerGeometry =
        _resolveColumnFooterGeometry(data);

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _buildIndicator(
            key: const ValueKey<String>('FullHeightColumnResizeIndicator'),
            x: data.x,
            geometry: geometry,
          ),
          if (footerGeometry != null)
            _buildIndicator(
              key: const ValueKey<String>('ColumnFooterResizeIndicator'),
              x: data.x,
              geometry: footerGeometry,
            ),
        ],
      ),
    );
  }

  Widget _buildIndicator({
    required Key key,
    required double x,
    required _ResizeIndicatorGeometry geometry,
  }) {
    final PlutoGridStyleConfig style = widget.stateManager.style;

    return Positioned(
      left: x,
      top: geometry.top,
      height: geometry.height,
      child: FractionalTranslation(
        translation: const Offset(-0.5, 0),
        child: AnimatedContainer(
          key: key,
          duration: style.columnResizeIndicatorAnimationDuration,
          curve: Curves.easeOut,
          width: _visible ? style.columnResizeIndicatorWidth : 0,
          color: style.columnResizeIndicatorColor,
        ),
      ),
    );
  }

  _ResizeIndicatorGeometry _resolveGeometry(
    PlutoColumnResizeIndicatorData data,
  ) {
    final PlutoGridStateManager stateManager = widget.stateManager;
    final double gridHeight = stateManager.maxHeight ?? 0;

    if (data.mode == PlutoColumnResizeIndicatorMode.header) {
      final bool expandedColumn =
          stateManager.showColumnGroups &&
          (data.column.group?.expandedColumn ?? false);
      final double top =
          stateManager.headerHeight +
          (expandedColumn ? 0 : stateManager.columnGroupHeight);
      final double height = expandedColumn
          ? stateManager.columnGroupHeight + stateManager.columnHeight
          : stateManager.columnHeight;

      return _ResizeIndicatorGeometry(top: top, height: height);
    }

    final double top =
        stateManager.headerHeight + _commonGroupHeaderHeight(data.column);
    final double viewportBottom =
        gridHeight -
        stateManager.footerHeight -
        stateManager.columnFooterHeight;
    final double bottom = _resolveLastRowBottom(viewportBottom);

    return _ResizeIndicatorGeometry(
      top: top,
      height: (bottom - top).clamp(0.0, double.infinity),
    );
  }

  _ResizeIndicatorGeometry? _resolveColumnFooterGeometry(
    PlutoColumnResizeIndicatorData data,
  ) {
    final PlutoGridStateManager stateManager = widget.stateManager;
    final double footerHeight = stateManager.columnFooterHeight;

    if (data.mode != PlutoColumnResizeIndicatorMode.fullHeight ||
        footerHeight <= 0) {
      return null;
    }

    final double gridHeight = stateManager.maxHeight ?? 0;

    return _ResizeIndicatorGeometry(
      top: gridHeight - stateManager.footerHeight - footerHeight,
      height: footerHeight,
    );
  }

  double _resolveLastRowBottom(double viewportBottom) {
    final PlutoGridStateManager stateManager = widget.stateManager;

    // A custom row wrapper can alter row geometry, so the viewport edge is the
    // only reliable lower bound in that case.
    if (stateManager.rowWrapper != null) {
      return viewportBottom;
    }

    final ScrollController? verticalScroll =
        stateManager.scroll.bodyRowsVertical;
    final double verticalOffset;

    if (verticalScroll != null && verticalScroll.hasClients) {
      verticalOffset = verticalScroll.offset;
    } else {
      verticalOffset = 0;
    }
    // PlutoGrid virtualizes rows. Derive the last row position from the total
    // row extent and current scroll offset instead of walking rendered cells.
    final int rowCount = stateManager.refRows.length;
    final double rowsHeight = rowCount == 0
        ? 0
        : rowCount * stateManager.rowTotalHeight -
              stateManager.style.rowBorderWidth;
    final double remainingRowsHeight = (rowsHeight - verticalOffset).clamp(
      0.0,
      double.infinity,
    );
    final double lastRowBottom =
        stateManager.rowsTopOffset +
        stateManager.gridBorderWidth +
        remainingRowsHeight;

    return lastRowBottom < viewportBottom ? lastRowBottom : viewportBottom;
  }

  double _commonGroupHeaderHeight(PlutoColumn column) {
    final PlutoGridStateManager stateManager = widget.stateManager;

    if (!stateManager.showColumnGroups) {
      return 0;
    }

    final PlutoColumn? nextColumn = _nextVisibleColumn(column);

    if (nextColumn == null) {
      return 0;
    }

    final List<PlutoColumnGroup> currentPath = _groupPath(column);
    final List<PlutoColumnGroup> nextPath = _groupPath(nextColumn);
    final List<PlutoColumnGroup> commonPath = <PlutoColumnGroup>[];
    final int commonLength = currentPath.length < nextPath.length
        ? currentPath.length
        : nextPath.length;

    for (int i = 0; i < commonLength; i += 1) {
      if (currentPath[i].key != nextPath[i].key) {
        break;
      }

      commonPath.add(currentPath[i]);
    }

    int depth = stateManager.columnGroupDepth(stateManager.columnGroups);
    double height = 0;

    for (final PlutoColumnGroup group in commonPath) {
      final int childrenDepth = group.hasChildren
          ? stateManager.columnGroupDepth(group.children!)
          : 0;
      final int titleDepth = group.hasChildren ? depth - childrenDepth : depth;

      height += titleDepth * stateManager.columnHeight;
      depth = childrenDepth;
    }

    return height;
  }

  PlutoColumn? _nextVisibleColumn(PlutoColumn column) {
    final PlutoGridStateManager stateManager = widget.stateManager;
    final List<PlutoColumn> columns = stateManager.showFrozenColumn
        ? <PlutoColumn>[
            ...stateManager.leftFrozenColumns,
            ...stateManager.bodyColumns,
            ...stateManager.rightFrozenColumns,
          ]
        : stateManager.columns;
    final int index = columns.indexWhere(
      (PlutoColumn e) => e.key == column.key,
    );
    final int nextIndex = index + 1;

    return index >= 0 && nextIndex < columns.length ? columns[nextIndex] : null;
  }

  List<PlutoColumnGroup> _groupPath(PlutoColumn column) {
    final PlutoColumnGroup? group = column.group;

    if (group == null) {
      return <PlutoColumnGroup>[];
    }

    return <PlutoColumnGroup>[
      ...group.parents.toList(growable: false).reversed,
      group,
    ];
  }
}

class _ResizeIndicatorGeometry {
  final double top;

  final double height;

  const _ResizeIndicatorGeometry({
    required this.top,
    required this.height,
  });
}
