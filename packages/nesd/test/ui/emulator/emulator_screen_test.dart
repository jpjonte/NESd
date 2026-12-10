import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/apu_debug/apu_debug_widget.dart';
import 'package:nesd/ui/emulator/nes_controller.dart';
import 'package:nesd/ui/emulator/tools/emulator_tool.dart';

import '../robot.dart';

void main() {
  testWidgets(
    'all four side rail panels lay out without error at an 800px window '
    'that over-subscribes them, the column scrolls, and the APU panel '
    'keeps its own scroll view',
    (tester) async {
      final r = Robot(tester)
        ..initSettings({
          'openTools': ['tileViewer', 'cartridgeInfo', 'debugger', 'apuDebug'],
          'recentRoms': [
            {
              'file': {
                'path': '/test/roms/nestest.nes',
                'name': '/test/roms/nestest.nes',
                'type': 'file',
              },
            },
          ],
        });

      await r.pumpApp();
      await r.mainMenu.tapFirstRomTile();
      r.emulator.expectEmulatorWidgetFound();

      // Let a real frame land so the APU panel has data to render.
      await r.waitUntil(() => find.text('Pulse 1').evaluate().isNotEmpty);

      // Wide enough to stay above dockedToolsMinWidth: this test targets
      // the docked host, not the compact one.
      tester.view.physicalSize =
          const Size(dockedToolsMinWidth + 200, 800) *
          tester.view.devicePixelRatio;
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pump();

      expect(tester.takeException(), isNull);

      final apuDebugBox =
          tester.renderObject(find.byType(ApuDebugWidget)) as RenderBox;

      expect(apuDebugBox.hasSize, isTrue);
      expect(apuDebugBox.size.height, greaterThan(0));

      // Match the docked column's own scroll view and the APU panel's.
      // `.first` is the panel's own and `.last` is the column's.
      final apuScrollables = find.ancestor(
        of: find.byType(ApuDebugWidget),
        matching: find.byType(Scrollable),
      );

      expect(
        tester
            .state<ScrollableState>(apuScrollables.first)
            .position
            .viewportDimension,
        EmulatorTool.apuDebug.minHeight,
      );

      final columnScrollableFinder = apuScrollables.last;

      final scrollableState = tester.state<ScrollableState>(
        columnScrollableFinder,
      );
      final position = scrollableState.position;

      expect(position.hasContentDimensions, isTrue);
      expect(position.viewportDimension, greaterThan(0));

      expect(position.maxScrollExtent, greaterThan(0));

      await tester.drag(columnScrollableFinder, const Offset(0, -100));
      await tester.pump();

      expect(scrollableState.position.pixels, greaterThan(0));

      await r.emulator.tapMenu();
      await r.menuScreen.tapQuitGame();
      await r.waitUntil(() => r.container.read(nesStateProvider) == null);
    },
  );
}
