import 'dart:typed_data';

import 'package:nesd/log/log_level.dart';
import 'package:nesd/nes/apu/mixer_settings.dart';
import 'package:nesd/nes/bus.dart';
import 'package:nesd/nes/cheat/cheat.dart';
import 'package:nesd/nes/database/database.dart';
import 'package:nesd/nes/debugger/breakpoint.dart';
import 'package:nesd/nes/fast_forward_speed.dart';
import 'package:nesd/nes/isolate/nes_bytes.dart';
import 'package:nesd/nes/region.dart';
import 'package:nesd/nes/turbo_speed.dart';
import 'package:nesd/ui/file_picker/file_system/filesystem_file.dart';

sealed class const NesCommand();

class const LoadRomCommand({
  required final NesBytes rom,
  required final FilesystemFile file,
  required final NesDatabaseEntry? databaseEntry,
  required final Region? region,
  required final bool rewindEnabled,
  required final List<Cheat> cheats,
  required final List<Breakpoint> breakpoints,
  final int rewindCaptureInterval = 1,
  final NesBytes? initialState,
  final NesBytes? sram,
  final bool suspended = false,
}) extends NesCommand;

class const ResetCommand() extends NesCommand;

class const HardResetCommand() extends NesCommand;

class const PauseCommand() extends NesCommand;

class const UnpauseCommand() extends NesCommand;

class const TogglePauseCommand() extends NesCommand;

class const NextFrameCommand() extends NesCommand;

class const SuspendCommand() extends NesCommand;

class const ResumeCommand() extends NesCommand;

class const StopCommand() extends NesCommand;

class const ShutdownCommand() extends NesCommand;

class const ButtonDownCommand({
  required final int controller,
  required final NesButton button,
  final bool turbo = false,
}) extends NesCommand;

class const ButtonUpCommand({
  required final int controller,
  required final NesButton button,
  final bool turbo = false,
}) extends NesCommand;

class const ButtonToggleCommand({
  required final int controller,
  required final NesButton button,
  final bool turbo = false,
}) extends NesCommand;

class const ToggleFastForwardCommand() extends NesCommand;

class const ToggleRewindCommand() extends NesCommand;

class const SetRewindEnabledCommand({required final bool enabled})
    extends NesCommand;

class const SetFastForwardCommand({required final bool enabled})
    extends NesCommand;

class const SetRewindCommand({required final bool enabled}) extends NesCommand;

class const BeginRewindScrubCommand({required final int requestId})
    extends NesCommand;

class const ScrubToCommand({required final int sequence}) extends NesCommand;

class const CommitRewindScrubCommand() extends NesCommand;

class const CancelRewindScrubCommand() extends NesCommand;

class const SetRegionCommand({
  /// Null means: auto-detect from database entry / filename (worker-side).
  required final Region? region,
}) extends NesCommand;

class const SetCheatsCommand({required final List<Cheat> cheats})
    extends NesCommand;

class const SetVolumeCommand({required final double volume}) extends NesCommand;

class const SetFastForwardSpeedCommand({required final FastForwardSpeed speed})
    extends NesCommand;

class const SetTurboSpeedCommand({required final TurboSpeed speed})
    extends NesCommand;

class const SetLowPassFilterCommand({required final bool enabled})
    extends NesCommand;

class const SetSwapDutyCyclesCommand({required final bool enabled})
    extends NesCommand;

class const SetOamCorruptionCommand({required final bool enabled})
    extends NesCommand;

class const SetRemoveSpriteLimitCommand({required final bool enabled})
    extends NesCommand;

class const SetMixerCommand({required final MixerSettings mixer})
    extends NesCommand;

class const SetPaletteCommand({required final Uint32List palette})
    extends NesCommand;

class const StartPcmDumpCommand({required final String path})
    extends NesCommand;

class const StopPcmDumpCommand() extends NesCommand;

class const AddBreakpointCommand({required final Breakpoint breakpoint})
    extends NesCommand;

class const RemoveBreakpointCommand({required final int address})
    extends NesCommand;

class const SetBreakpointsCommand({required final List<Breakpoint> breakpoints})
    extends NesCommand;

class const StepIntoCommand() extends NesCommand;

class const StepOverCommand() extends NesCommand;

class const StepOutCommand() extends NesCommand;

class const SetDebuggerActiveCommand({required final bool active})
    extends NesCommand;

class const SetExecutionLogEnabledCommand({required final bool enabled})
    extends NesCommand;

class const SetApuDebugEnabledCommand({required final bool enabled})
    extends NesCommand;

class const SaveStateRequest({required final int requestId}) extends NesCommand;

class const LoadStateCommand({required final NesBytes state})
    extends NesCommand;

class const UndoLoadStateCommand() extends NesCommand;

class const SaveSramRequest({required final int requestId}) extends NesCommand;

class const LoadSramCommand({required final NesBytes sram}) extends NesCommand;

class const ThumbnailRequest({required final int requestId}) extends NesCommand;

class const TileDebugRequest({required final int requestId}) extends NesCommand;

class const RepaintFrameRequest({
  required final int requestId,
  required final Uint32List palette,
}) extends NesCommand;

class const ReleaseFrameCommand({
  /// The `FrameEvent.frameHandle` of the frame to return to the pool.
  required final int frameHandle,
}) extends NesCommand;

class const SetZapperPositionCommand({
  required final double? x,
  required final double? y,
}) extends NesCommand;

class const ZapperPullCommand() extends NesCommand;

class const ZapperReleaseCommand() extends NesCommand;

class const SetLogLevelCommand({required final LogLevel level})
    extends NesCommand;
