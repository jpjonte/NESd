import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:nesd/log/log_record.dart';
import 'package:nesd/nes/apu/apu_channel_samples.dart';
import 'package:nesd/nes/debugger/breakpoint.dart';
import 'package:nesd/nes/debugger/debugger_state.dart';
import 'package:nesd/nes/debugger/execution_log_state.dart';
import 'package:nesd/nes/isolate/apu_debug_state.dart';
import 'package:nesd/nes/isolate/nes_bytes.dart';

sealed class const NesIsolateEvent();

class const IsolateReadyEvent({required final SendPort commandPort})
    extends NesIsolateEvent;

class const RomLoadedEvent({
  required final bool hasZapper,

  /// Why `LoadRomCommand.initialState` was not applied; null when it was
  /// applied or there was none.
  final String? initialStateError,
}) extends NesIsolateEvent;

class const RomLoadFailedEvent({required final String message})
    extends NesIsolateEvent;

sealed class const FramePixels();

/// The frame lives at [address] in the worker's native memory.
class const PointerFramePixels({required final int address})
    extends FramePixels;

class const InlineFramePixels({required final Uint8List bytes})
    extends FramePixels;

class const FrameEvent({
  required final int frameHandle,
  required final FramePixels pixels,
  required final int width,
  required final int height,
  required final int frameTimeMicroseconds,
  required final int sleepTimeMicroseconds,
  required final int frame,
  required final int rewindSize,
}) extends NesIsolateEvent;

class const StatusEvent({
  required final bool running,
  required final bool paused,
  required final bool fastForward,
  required final bool rewind,
  required final bool scrubbing,
  required final bool canUndoLoadState,
  required final int frame,
  required final bool frameStepping,
}) extends NesIsolateEvent;

class const RewindScrubBeganResponse({
  required final int requestId,
  required final bool available,
  required final int oldestSequence,
  required final int newestSequence,
  required final int captureInterval,
  required final int frameRate,
  required final List<int> thumbnailSequences,
  required final NesBytes thumbnails,
  required final int thumbnailWidth,
  required final int thumbnailHeight,
}) extends NesIsolateEvent;

class const RewindScrubPositionEvent({
  required final int sequence,
  required final bool settled,
}) extends NesIsolateEvent;

/// Once-per-second audio-path health sample from the worker. `logLine`
/// is the on-device wire format scraped by bin/perf tooling — treat it
/// as a stable format.
class const AudioStatsEvent({
  required final int timestampMilliseconds,
  required final int exhaustDelta,
  required final int fullDelta,
  required final int fillMin,
  required final int fillMax,
  required final int popMax,
}) extends NesIsolateEvent {
  String get logLine =>
      'NESD_AUDIO ts=$timestampMilliseconds exhaust=$exhaustDelta '
      'full=$fullDelta fill_min=$fillMin fill_max=$fillMax '
      'pop_max=$popMax';
}

class const ErrorEvent({
  required final String message,
  final String? stackTrace,
}) extends NesIsolateEvent {
  factory from(Object error, StackTrace stackTrace) =>
      ErrorEvent(message: '$error', stackTrace: '$stackTrace');
}

class const DebuggerEvent({
  required final DebuggerState state,
  required final NesBytes cpuMemory,
}) extends NesIsolateEvent;

class const ExecutionLogEvent({required final List<ExecutionLogLine> lines})
    extends NesIsolateEvent;

/// The per-channel sample views carried by one [ApuDebugEvent], sliced
/// out of its single packed payload by [ApuDebugEvent.unpackSamples].
@immutable
class const ApuDebugSamples({
  /// Channel lanes, each `sampleCount` long. Values are raw channel
  /// outputs, not normalized.
  required final Uint8List pulse1,
  required final Uint8List pulse2,
  required final Uint8List triangle,
  required final Uint8List noise,
  required final Uint8List dmc,
  required final List<Uint8List> expansion,

  /// The mixed output, pre-volume, in the range 0-1.
  required final Float32List mix,
});

class const ApuDebugEvent({
  /// [channelCount] `sampleCount`-byte lanes packed back to back; see
  /// [ApuDebugEvent.pack] for the order.
  required final NesBytes channelSamples,

  /// The frame's mixed samples as float32 bytes, pre-volume. Exactly
  /// [sampleCount] floats, unlike [channelSamples] the receiver has no
  /// separate length to slice against.
  required final NesBytes mixSamples,
  required final int sampleCount,
  required final PulseDebugState pulse1,
  required final PulseDebugState pulse2,
  required final TriangleDebugState triangle,
  required final NoiseDebugState noise,
  required final DmcDebugState dmc,
  required final int expansionLaneCount,
  required final Mmc5DebugState? mmc5,
  required final Namco163DebugState? n163,
  required final Sunsoft5BDebugState? sunsoft5b,

  /// CPU frequency in Hz for the active region, for deriving channel
  /// frequencies UI-side.
  required final int cpuFrequency,
}) extends NesIsolateEvent {
  /// Packs the first [sampleCount] entries of [channels] and [mix] into
  /// one transferable payload, in [_channelOrder].
  ///
  /// This is the only place the layout is written, [unpackSamples] is the
  /// only place it is read. Keep the two in step.
  factory pack({
    required ApuChannelSamples channels,
    required Float32List mix,
    required int sampleCount,
    required PulseDebugState pulse1,
    required PulseDebugState pulse2,
    required TriangleDebugState triangle,
    required NoiseDebugState noise,
    required DmcDebugState dmc,
    required Mmc5DebugState? mmc5,
    required Namco163DebugState? n163,
    required Sunsoft5BDebugState? sunsoft5b,
    required int cpuFrequency,
  }) {
    assert(sampleCount > 0, 'sampleCount must be positive');
    assert(
      mix.length == sampleCount,
      'mix has ${mix.length} samples, expected $sampleCount',
    );
    assert(
      channels.length >= sampleCount,
      'channel buffers hold ${channels.length}, need $sampleCount',
    );

    final lanes = _channelOrder(channels);
    final packed = Uint8List(lanes.length * sampleCount);

    for (var i = 0; i < lanes.length; i++) {
      packed.setRange(i * sampleCount, (i + 1) * sampleCount, lanes[i]);
    }

    return ApuDebugEvent(
      channelSamples: NesBytes.fromList([packed]),
      mixSamples: NesBytes.fromList([mix]),
      sampleCount: sampleCount,
      pulse1: pulse1,
      pulse2: pulse2,
      triangle: triangle,
      noise: noise,
      dmc: dmc,
      expansionLaneCount: channels.expansion.length,
      mmc5: mmc5,
      n163: n163,
      sunsoft5b: sunsoft5b,
      cpuFrequency: cpuFrequency,
    );
  }

  /// The packing order. Both halves of the protocol derive their offsets
  /// from this list, so reordering it moves the sender and the receiver
  /// together.
  static List<Uint8List> _channelOrder(ApuChannelSamples channels) => [
    channels.pulse1,
    channels.pulse2,
    channels.triangle,
    channels.noise,
    channels.dmc,
    ...channels.expansion,
  ];

  static const builtinChannelCount = 5;

  int get channelCount => builtinChannelCount + expansionLaneCount;

  /// Materializes the payload and slices it back into per-channel views.
  ApuDebugSamples unpackSamples() {
    final bytes = channelSamples.materialize().asUint8List();
    final mix = mixSamples.materialize().asFloat32List();

    if (bytes.length != channelCount * sampleCount ||
        mix.length != sampleCount) {
      throw StateError(
        'APU debug payload does not match sampleCount=$sampleCount: '
        'channel bytes=${bytes.length} '
        '(expected ${channelCount * sampleCount}), '
        'mix=${mix.length} (expected $sampleCount)',
      );
    }

    Uint8List lane(int index) => Uint8List.sublistView(
      bytes,
      index * sampleCount,
      (index + 1) * sampleCount,
    );

    return ApuDebugSamples(
      pulse1: lane(0),
      pulse2: lane(1),
      triangle: lane(2),
      noise: lane(3),
      dmc: lane(4),
      expansion: List.generate(
        expansionLaneCount,
        (i) => lane(builtinChannelCount + i),
        growable: false,
      ),
      mix: mix,
    );
  }
}

class const BreakpointsEvent({
  required final String romHash,
  required final List<Breakpoint> breakpoints,
}) extends NesIsolateEvent;

class const SaveStateResponse({
  required final int requestId,
  required final NesBytes? state,
}) extends NesIsolateEvent;

class const SramResponse({
  required final int requestId,
  required final NesBytes? sram,
}) extends NesIsolateEvent;

class const ThumbnailResponse({
  required final int requestId,
  required final NesBytes pixels,
  required final int width,
  required final int height,
}) extends NesIsolateEvent;

class const RepaintFrameResponse({
  required final int requestId,
  required final NesBytes? pixels,
  required final int width,
  required final int height,
}) extends NesIsolateEvent;

class const TileDebugResponse({
  required final int requestId,
  required final NesBytes ppuMemory,
  required final int ppuCtrl,
  required final int v,
  required final int t,
  required final int x,
}) extends NesIsolateEvent;

class const StoppedEvent() extends NesIsolateEvent;

class const LogEvent({required final LogRecord record}) extends NesIsolateEvent;
