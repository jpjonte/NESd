part of '../input_action.dart';

class const ToggleTool({
  required final EmulatorTool tool,
  required super.title,
  required super.code,
}) extends InputAction;

class const FocusTools({required super.title, required super.code})
    extends InputAction;

const toggleDisplay = ToggleTool(
  tool: .display,
  title: 'Toggle Display',
  code: 'tool.display',
);

const toggleAudio = ToggleTool(
  tool: .audio,
  title: 'Toggle Audio',
  code: 'tool.audio',
);

const toggleTileViewer = ToggleTool(
  tool: .tileViewer,
  title: 'Toggle Tile Viewer',
  code: 'tool.tileViewer',
);

const toggleCartridgeInfo = ToggleTool(
  tool: .cartridgeInfo,
  title: 'Toggle Cartridge Info',
  code: 'tool.cartridgeInfo',
);

const toggleDebugger = ToggleTool(
  tool: .debugger,
  title: 'Toggle Debugger',
  code: 'tool.debugger',
);

const toggleApuDebug = ToggleTool(
  tool: .apuDebug,
  title: 'Toggle APU Debug',
  code: 'tool.apuDebug',
);

const toggleExecutionLog = ToggleTool(
  tool: .executionLog,
  title: 'Toggle Execution Log',
  code: 'tool.executionLog',
);

const focusTools = FocusTools(title: 'Focus Tools', code: 'tool.focus');
