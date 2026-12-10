import 'dart:typed_data';

import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/apu/channel/dmc_channel_state.dart';
import 'package:nesd/nes/apu/channel/noise_channel_state.dart';
import 'package:nesd/nes/apu/channel/pulse_channel_state.dart';
import 'package:nesd/nes/apu/channel/triangle_channel_state.dart';
import 'package:nesd/nes/apu/frame_counter/frame_counter_state.dart';
import 'package:nesd/nes/serialization/nesd_uint64.dart';

class const APUState({
  required final int cycles,
  required final int sampleIndex,
  required final Float32List sampleBuffer,
  required final int pulse1Samples,
  required final int pulse2Samples,
  required final int triangleSamples,
  required final int dmcSamples,
  required final double expansionSamples,
  required final int sampleStart,
  required final FrameCounterState frameCounterState,
  required final PulseChannelState pulse1State,
  required final PulseChannelState pulse2State,
  required final TriangleChannelState triangleState,
  required final NoiseChannelState noiseState,
  required final DMCChannelState dmcState,
}) {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => APUState._version0(reader),
      1 => APUState._version1(reader),
      2 => APUState._version2(reader),
      _ => throw InvalidSerializationVersion('APUState', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return APUState(
      cycles: reader.get(nesdUint64),
      sampleIndex: reader.get(nesdUint64),
      sampleBuffer: Float32List.fromList(reader.get(list(float32))),
      pulse1Samples: reader.get(nesdUint64),
      pulse2Samples: reader.get(nesdUint64),
      triangleSamples: reader.get(nesdUint64),
      dmcSamples: reader.get(nesdUint64),
      expansionSamples: 0,
      sampleStart: reader.get(nesdUint64),
      frameCounterState: FrameCounterState.deserialize(reader),
      pulse1State: PulseChannelState.deserialize(reader),
      pulse2State: PulseChannelState.deserialize(reader),
      triangleState: TriangleChannelState.deserialize(reader),
      noiseState: NoiseChannelState.deserialize(reader),
      dmcState: DMCChannelState.deserialize(reader),
    );
  }

  factory _version1(PayloadReader reader) {
    return APUState(
      cycles: reader.get(nesdUint64),
      sampleIndex: reader.get(nesdUint64),
      sampleBuffer: reader.get(float32List(lengthType: uint32)),
      pulse1Samples: reader.get(nesdUint64),
      pulse2Samples: reader.get(nesdUint64),
      triangleSamples: reader.get(nesdUint64),
      dmcSamples: reader.get(nesdUint64),
      expansionSamples: 0,
      sampleStart: reader.get(nesdUint64),
      frameCounterState: FrameCounterState.deserialize(reader),
      pulse1State: PulseChannelState.deserialize(reader),
      pulse2State: PulseChannelState.deserialize(reader),
      triangleState: TriangleChannelState.deserialize(reader),
      noiseState: NoiseChannelState.deserialize(reader),
      dmcState: DMCChannelState.deserialize(reader),
    );
  }

  factory _version2(PayloadReader reader) {
    return APUState(
      cycles: reader.get(nesdUint64),
      sampleIndex: reader.get(nesdUint64),
      sampleBuffer: reader.get(float32List(lengthType: uint32)),
      pulse1Samples: reader.get(nesdUint64),
      pulse2Samples: reader.get(nesdUint64),
      triangleSamples: reader.get(nesdUint64),
      dmcSamples: reader.get(nesdUint64),
      expansionSamples: reader.get(float64),
      sampleStart: reader.get(nesdUint64),
      frameCounterState: FrameCounterState.deserialize(reader),
      pulse1State: PulseChannelState.deserialize(reader),
      pulse2State: PulseChannelState.deserialize(reader),
      triangleState: TriangleChannelState.deserialize(reader),
      noiseState: NoiseChannelState.deserialize(reader),
      dmcState: DMCChannelState.deserialize(reader),
    );
  }

  void serialize(PayloadWriter writer) {
    writer
      ..set(uint8, 2) // version
      ..set(nesdUint64, cycles)
      ..set(nesdUint64, sampleIndex)
      ..set(float32List(lengthType: uint32), sampleBuffer)
      ..set(nesdUint64, pulse1Samples)
      ..set(nesdUint64, pulse2Samples)
      ..set(nesdUint64, triangleSamples)
      ..set(nesdUint64, dmcSamples)
      ..set(float64, expansionSamples)
      ..set(nesdUint64, sampleStart);

    frameCounterState.serialize(writer);
    pulse1State.serialize(writer);
    pulse2State.serialize(writer);
    triangleState.serialize(writer);
    noiseState.serialize(writer);
    dmcState.serialize(writer);
  }
}
