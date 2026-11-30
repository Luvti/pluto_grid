import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';

/// Scrolls the body horizontally for wheel, trackpad and touch input that
/// lands on a frozen section.
///
/// Frozen columns sit outside the body's horizontal scroll view, so a
/// horizontal swipe or a Shift+wheel tick over them used to do nothing. The
/// body and the column headers share one linked horizontal group, so this
/// drives the body rows' position the same way the body's own [Scrollable]
/// would.
///
/// The frozen section's own vertical scroll view sits deeper and wins
/// vertical input: it resolves pointer signals first and takes vertical drags
/// in the gesture arena.
class PlutoHorizontalScrollForwarder extends StatefulWidget {
  const PlutoHorizontalScrollForwarder({
    required this.stateManager,
    required this.child,
    super.key,
  });

  final PlutoGridStateManager stateManager;

  final Widget child;

  @override
  State<PlutoHorizontalScrollForwarder> createState() =>
      _PlutoHorizontalScrollForwarderState();
}

class _PlutoHorizontalScrollForwarderState
    extends State<PlutoHorizontalScrollForwarder> {
  Drag? _drag;

  ScrollHoldController? _hold;

  ScrollPosition? get _position {
    final ScrollController? controller =
        widget.stateManager.scroll.bodyRowsHorizontal;
    if (controller == null || !controller.hasClients) {
      return null;
    }
    return controller.position;
  }

  /// The horizontal part of a wheel or trackpad scroll signal. A mouse wheel
  /// held with an axis modifier (Shift by default) scrolls horizontally, as
  /// in [Scrollable].
  double _horizontalDelta(PointerScrollEvent event, ScrollPosition position) {
    final ScrollBehavior behavior = ScrollConfiguration.of(context);
    final bool flipAxes =
        event.kind == PointerDeviceKind.mouse &&
        HardwareKeyboard.instance.logicalKeysPressed.any(
          behavior.pointerAxisModifiers.contains,
        );
    final double delta = flipAxes ? event.scrollDelta.dy : event.scrollDelta.dx;
    return axisDirectionIsReversed(position.axisDirection) ? -delta : delta;
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) {
      return;
    }
    final ScrollPosition? position = _position;
    if (position == null ||
        !position.physics.shouldAcceptUserOffset(position)) {
      return;
    }
    final double delta = _horizontalDelta(event, position);
    final double target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    // At the edge the signal stays free for an enclosing scroll view.
    if (delta == 0 || target == position.pixels) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (
      PointerSignalEvent resolved,
    ) {
      final ScrollPosition? current = _position;
      if (current == null || resolved is! PointerScrollEvent) {
        return;
      }
      current.pointerScroll(_horizontalDelta(resolved, current));
    });
  }

  void _handleDragDown(DragDownDetails details) {
    assert(_drag == null, 'A drag is still running at pointer down.');
    assert(_hold == null, 'A hold is still running at pointer down.');
    _hold = _position?.hold(_disposeHold);
  }

  void _handleDragStart(DragStartDetails details) {
    assert(_drag == null, 'A drag is already running.');
    _drag = _position?.drag(details, _disposeDrag);
    assert(_hold == null, 'Starting a drag releases the hold.');
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    _drag?.update(details);
  }

  void _handleDragEnd(DragEndDetails details) {
    _drag?.end(details);
    assert(_drag == null, 'Ending a drag disposes it.');
  }

  void _handleDragCancel() {
    _hold?.cancel();
    _drag?.cancel();
    assert(_hold == null, 'Cancelling releases the hold.');
    assert(_drag == null, 'Cancelling disposes the drag.');
  }

  void _disposeHold() {
    _hold = null;
  }

  void _disposeDrag() {
    _drag = null;
  }

  @override
  void dispose() {
    _hold?.cancel();
    _drag?.cancel();
    super.dispose();
  }

  Map<Type, GestureRecognizerFactory> _gestures(BuildContext context) {
    final ScrollBehavior behavior = ScrollConfiguration.of(context);
    final ScrollPhysics physics = behavior.getScrollPhysics(context);
    final DeviceGestureSettings? gestureSettings =
        MediaQuery.maybeGestureSettingsOf(context);
    return <Type, GestureRecognizerFactory>{
      HorizontalDragGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<HorizontalDragGestureRecognizer>(
            () => HorizontalDragGestureRecognizer(
              supportedDevices: behavior.dragDevices,
            ),
            (HorizontalDragGestureRecognizer instance) {
              instance
                ..onDown = _handleDragDown
                ..onStart = _handleDragStart
                ..onUpdate = _handleDragUpdate
                ..onEnd = _handleDragEnd
                ..onCancel = _handleDragCancel
                ..minFlingDistance = physics.minFlingDistance
                ..minFlingVelocity = physics.minFlingVelocity
                ..maxFlingVelocity = physics.maxFlingVelocity
                ..velocityTrackerBuilder = behavior.velocityTrackerBuilder(
                  context,
                )
                ..dragStartBehavior = DragStartBehavior.start
                ..multitouchDragStrategy = behavior.getMultitouchDragStrategy(
                  context,
                )
                ..gestureSettings = gestureSettings
                ..supportedDevices = behavior.dragDevices;
            },
          ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerSignal: _handlePointerSignal,
      child: RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        gestures: _gestures(context),
        child: widget.child,
      ),
    );
  }
}
