import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:nesd/nes/apu/tables.dart';
import 'package:nesd/nes/isolate/apu_debug_state.dart';
import 'package:nesd/nes/isolate/nes_isolate_event.dart';

const _noteNames = [
  'C-',
  'C#',
  'D-',
  'D#',
  'E-',
  'F-',
  'F#',
  'G-',
  'G#',
  'A-',
  'A#',
  'B-',
];

/// Note name for [frequency] in Hz, formatted FamiTracker-style with a
/// two-character note and an octave (`A-4`, `A#4`). Octaves run -1 to 9.
///
/// Returns `'---'` for frequencies that name no note: non-positive,
/// non-finite (a zero timer period divides to infinity), or outside the
/// 0-127 MIDI range.
String noteName(double frequency) {
  if (!frequency.isFinite || frequency <= 0) {
    return '---';
  }

  final midi = (69 + 12 * (log(frequency / 440) / ln2)).round();

  if (midi < 0 || midi > 127) {
    return '---';
  }

  final octave = (midi ~/ 12) - 1;

  return '${_noteNames[midi % 12]}$octave';
}

/// Immutable UI-side snapshot of one [ApuDebugEvent], with the sample
/// buffers materialized and the derived readouts (frequency, note name,
/// duty) the panel displays.
@immutable
class const ApuDebugData({
  required final Uint8List pulse1Samples,
  required final Uint8List pulse2Samples,
  required final Uint8List triangleSamples,
  required final Uint8List noiseSamples,
  required final Uint8List dmcSamples,
  required final Float32List mixSamples,
  required final PulseDebugState pulse1,
  required final PulseDebugState pulse2,
  required final TriangleDebugState triangle,
  required final NoiseDebugState noise,
  required final DmcDebugState dmc,
  required final List<Uint8List> expansionSamples,
  required final Mmc5DebugState? mmc5,
  required final Namco163DebugState? n163,
  required final Sunsoft5BDebugState? sunsoft5b,
  required final int cpuFrequency,
}) {
  factory fromEvent(ApuDebugEvent event) {
    final samples = event.unpackSamples();

    return ApuDebugData(
      pulse1Samples: samples.pulse1,
      pulse2Samples: samples.pulse2,
      triangleSamples: samples.triangle,
      noiseSamples: samples.noise,
      dmcSamples: samples.dmc,
      mixSamples: samples.mix,
      pulse1: event.pulse1,
      pulse2: event.pulse2,
      triangle: event.triangle,
      noise: event.noise,
      dmc: event.dmc,
      expansionSamples: samples.expansion,
      mmc5: event.mmc5,
      n163: event.n163,
      sunsoft5b: event.sunsoft5b,
      cpuFrequency: event.cpuFrequency,
    );
  }

  static const _dutyLabels = ['12.5%', '25%', '50%', '75%'];

  double pulseFrequency(PulseDebugState pulse) =>
      cpuFrequency / (16 * (pulse.timerPeriod + 1));

  double get triangleFrequency =>
      cpuFrequency / (32 * (triangle.timerPeriod + 1));

  double n163Frequency(
    Namco163DebugState n163,
    Namco163ChannelDebugState channel,
  ) =>
      cpuFrequency *
      channel.frequency /
      (n163SlotCycles * 65536 * channel.waveLength * n163.enabledChannels);

  double sunsoft5bFrequency(Sunsoft5BChannelDebugState channel) =>
      cpuFrequency / (32 * channel.tonePeriod);

  /// Duty percentage for [pulse], or `?<raw>` if the selector is outside 0-3,
  /// so we don't crash inside `build`.
  String dutyLabel(PulseDebugState pulse) =>
      pulse.duty >= 0 && pulse.duty < _dutyLabels.length
      ? _dutyLabels[pulse.duty]
      : '?${pulse.duty}';

  String get noiseModeLabel => noise.mode ? 'short' : 'long';
}
