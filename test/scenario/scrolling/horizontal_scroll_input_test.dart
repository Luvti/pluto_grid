import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';

import '../../helper/column_helper.dart';
import '../../helper/row_helper.dart';
import '../../helper/test_helper_util.dart';

void desktopTestWidgets(String description, WidgetTesterCallback callback) {
  testWidgets(description, (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await callback(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

void main() {
  late PlutoGridStateManager stateManager;

  /// Ten 200 px columns in a 700 px grid; the first one is frozen, so the
  /// body shows about two and a half of the other nine.
  Future<void> buildGrid(
    WidgetTester tester, {
    double columnCacheExtent = 0,
    bool columnResizeRequiresDwell = false,
    Duration resizeDelay = Duration.zero,
  }) async {
    final List<PlutoColumn> columns = ColumnHelper.textColumn(
      'column',
      count: 10,
      width: 200,
    );
    columns.first.frozen = PlutoColumnFrozen.start;
    final List<PlutoRow<dynamic>> rows = RowHelper.count(40, columns);

    await TestHelperUtil.changeWidth(tester: tester, width: 700, height: 500);
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: PlutoGrid(
            columns: columns,
            rows: rows,
            configuration: PlutoGridConfiguration(
              columnCacheExtent: columnCacheExtent,
              style: PlutoGridStyleConfig(
                columnResizeIndicatorMode:
                    PlutoColumnResizeIndicatorMode.fullHeight,
                columnResizeCursorDelay: resizeDelay,
                columnResizeIndicatorHoverDelay: resizeDelay,
                columnResizeRequiresDwell: columnResizeRequiresDwell,
              ),
            ),
            onLoaded: (PlutoGridOnLoadedEvent event) {
              stateManager = event.stateManager;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double horizontalOffset() => stateManager.scroll.bodyRowsHorizontal!.offset;

  double verticalOffset() => stateManager.scroll.bodyRowsVertical!.offset;

  Offset frozenCell(WidgetTester tester) =>
      tester.getCenter(find.text('column0 value 3'));

  Future<TestPointer> hoverMouse(WidgetTester tester, Offset at) async {
    final TestPointer mouse = TestPointer(1, PointerDeviceKind.mouse);
    tester.binding.handlePointerEvent(mouse.hover(at));
    await tester.pump();
    return mouse;
  }

  group('frozen columns', () {
    desktopTestWidgets('a trackpad swipe scrolls the body horizontally', (
      WidgetTester tester,
    ) async {
      await buildGrid(tester);
      final Offset at = frozenCell(tester);
      final TestPointer pad = TestPointer(2, PointerDeviceKind.trackpad);

      tester.binding.handlePointerEvent(pad.addPointer(location: at));
      tester.binding.handlePointerEvent(pad.panZoomStart(at));
      for (int i = 1; i <= 5; i++) {
        tester.binding.handlePointerEvent(
          pad.panZoomUpdate(at, pan: Offset(-30.0 * i, 0)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      tester.binding.handlePointerEvent(pad.panZoomEnd());
      await tester.pumpAndSettle();

      expect(horizontalOffset(), greaterThan(0));
      expect(verticalOffset(), 0);
    });

    desktopTestWidgets('Shift and the wheel scroll the body horizontally', (
      WidgetTester tester,
    ) async {
      await buildGrid(tester);
      final TestPointer mouse = await hoverMouse(tester, frozenCell(tester));

      await simulateKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      tester.binding.handlePointerEvent(mouse.scroll(const Offset(0, 100)));
      await tester.pump();
      await simulateKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(horizontalOffset(), 100);
      expect(verticalOffset(), 0);
    });

    desktopTestWidgets('the wheel alone still scrolls the rows', (
      WidgetTester tester,
    ) async {
      await buildGrid(tester);
      final TestPointer mouse = await hoverMouse(tester, frozenCell(tester));

      tester.binding.handlePointerEvent(mouse.scroll(const Offset(0, 100)));
      await tester.pump();

      expect(verticalOffset(), 100);
      expect(horizontalOffset(), 0);
    });
  });

  desktopTestWidgets(
    'Shift and the wheel over a column boundary scroll horizontally',
    (WidgetTester tester) async {
      await buildGrid(tester);
      final Offset boundary = Offset(
        tester
            .getCenter(
              find.byKey(
                const ValueKey<String>(
                  'body_resize_handle_column1',
                ),
              ),
            )
            .dx,
        tester.getCenter(find.text('column1 value 3')).dy,
      );
      final TestPointer mouse = await hoverMouse(tester, boundary);

      await simulateKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      tester.binding.handlePointerEvent(mouse.scroll(const Offset(0, 100)));
      await tester.pump();
      await simulateKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(verticalOffset(), 0);
      expect(horizontalOffset(), 100);
    },
  );

  group('columnResizeRequiresDwell', () {
    const Duration delay = Duration(milliseconds: 600);
    const ValueKey<String> handleKey = ValueKey<String>(
      'body_resize_handle_column1',
    );

    Future<double> dragBoundary(
      WidgetTester tester, {
      required Duration restFor,
    }) async {
      final Offset at = tester.getCenter(find.byKey(handleKey));
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(at);
      await tester.pump(restFor);
      await mouse.down(at);
      await mouse.moveTo(at + const Offset(60, 0));
      await mouse.up();
      await tester.pumpAndSettle();
      await mouse.removePointer();
      return stateManager.refColumns
          .firstWhere((PlutoColumn column) => column.field == 'column1')
          .width;
    }

    MouseCursor handleCursor(WidgetTester tester) => tester
        .widget<MouseRegion>(
          find
              .descendant(
                of: find.byKey(handleKey),
                matching: find.byType(MouseRegion),
              )
              .first,
        )
        .cursor;

    desktopTestWidgets('a press before the dwell does not resize', (
      WidgetTester tester,
    ) async {
      await buildGrid(
        tester,
        columnResizeRequiresDwell: true,
        resizeDelay: delay,
      );

      expect(await dragBoundary(tester, restFor: Duration.zero), 200);
    });

    desktopTestWidgets('a press after the dwell resizes', (
      WidgetTester tester,
    ) async {
      await buildGrid(
        tester,
        columnResizeRequiresDwell: true,
        resizeDelay: delay,
      );

      expect(
        await dragBoundary(
          tester,
          restFor: delay + const Duration(milliseconds: 50),
        ),
        260,
      );
    });

    desktopTestWidgets('scrolling starts the dwell again', (
      WidgetTester tester,
    ) async {
      await buildGrid(
        tester,
        columnResizeRequiresDwell: true,
        resizeDelay: delay,
      );
      final Offset at = tester.getCenter(find.byKey(handleKey));
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(at);

      await tester.pump(const Duration(milliseconds: 400));
      // A small scroll keeps the boundary under the pointer but moves it.
      stateManager.scroll.bodyRowsHorizontal!.jumpTo(3);
      await tester.pump(const Duration(milliseconds: 300));
      expect(handleCursor(tester), isNot(SystemMouseCursors.resizeLeftRight));

      await tester.pump(delay);
      expect(handleCursor(tester), SystemMouseCursors.resizeLeftRight);
      await mouse.removePointer();
    });

    desktopTestWidgets('without the flag a press resizes at once', (
      WidgetTester tester,
    ) async {
      await buildGrid(tester);

      expect(await dragBoundary(tester, restFor: Duration.zero), 260);
    });
  });

  group('columnCacheExtent', () {
    desktopTestWidgets('at 0 only the visible columns are built', (
      WidgetTester tester,
    ) async {
      await buildGrid(tester);

      expect(find.text('column2 value 0'), findsOneWidget);
      expect(find.text('column5 value 0'), findsNothing);
    });

    desktopTestWidgets('at 1 a viewport past each edge is built too', (
      WidgetTester tester,
    ) async {
      await buildGrid(tester, columnCacheExtent: 1);

      expect(find.text('column5 value 0'), findsOneWidget);
      expect(find.text('column9 value 0'), findsNothing);
    });

    desktopTestWidgets(
      'rows mounted while scrolling vertically build the cache once they settle',
      (WidgetTester tester) async {
        await buildGrid(tester, columnCacheExtent: 1);
        final ScrollController vertical = stateManager.scroll.bodyRowsVertical!;

        vertical.jumpTo(vertical.position.maxScrollExtent);
        await tester.pump();

        expect(find.text('column1 value 39'), findsOneWidget);
        expect(find.text('column5 value 39'), findsNothing);
        expect(stateManager.scroll.verticalScrollSettled.value, isFalse);

        for (int i = 0; i < PlutoGridSettings.columnCacheSettleFrames; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        expect(stateManager.scroll.verticalScrollSettled.value, isTrue);
        expect(find.text('column5 value 39'), findsOneWidget);
      },
    );
  });
}
