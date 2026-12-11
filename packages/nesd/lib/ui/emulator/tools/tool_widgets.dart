import 'package:material_ui/material_ui.dart';
import 'package:nesd/ui/emulator/apu_debug/apu_debug_widget.dart';
import 'package:nesd/ui/emulator/cartridge_info.dart';
import 'package:nesd/ui/emulator/debugger/debugger_widget.dart';
import 'package:nesd/ui/emulator/execution_log/execution_log_widget.dart';
import 'package:nesd/ui/emulator/tile_debug.dart';
import 'package:nesd/ui/emulator/tools/audio_tool.dart';
import 'package:nesd/ui/emulator/tools/display_tool.dart';
import 'package:nesd/ui/emulator/tools/emulator_tool.dart';

Widget emulatorToolWidget(EmulatorTool tool, CartridgeInfo? cartridgeInfo) =>
    ExcludeFocus(
      excluding: tool.pointerOnly,
      child: switch (tool) {
        .display => const DisplayToolWidget(),
        .audio => const AudioToolWidget(),
        EmulatorTool.tileViewer => const TileDebugWidget(),
        .cartridgeInfo =>
          cartridgeInfo != null
              ? CartridgeInfoWidget(info: cartridgeInfo)
              : const SizedBox.shrink(),
        .debugger => const DebuggerWidget(),
        .apuDebug => const ApuDebugWidget(),
        .executionLog => const ExecutionLogWidget(),
      },
    );
