import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/apu/unit/envelope_unit_state.dart';
import 'package:nesd/nes/apu/unit/length_counter_unit_state.dart';

class const NoiseChannelState({
  required final bool enabled,
  required final bool constantVolume,
  required final int volume,
  required final int timerPeriod,
  required final int timer,
  required final int shiftRegister,
  required final bool mode,
  required final EnvelopeUnitState envelopeState,
  required final LengthCounterUnitState lengthCounterState,
}) {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      2 => NoiseChannelState._version2(reader),
      1 => NoiseChannelState._version1(reader),
      0 => NoiseChannelState._version0(reader),
      _ => throw InvalidSerializationVersion('NoiseChannelState', version),
    };
  }

  factory _version1(PayloadReader reader) {
    return NoiseChannelState(
      enabled: reader.get(boolean),
      constantVolume: reader.get(boolean),
      volume: reader.get(uint8),
      timerPeriod: reader.get(uint8),
      timer: reader.get(uint8),
      shiftRegister: reader.get(uint8),
      mode: reader.get(boolean),
      envelopeState: EnvelopeUnitState.deserialize(reader),
      lengthCounterState: LengthCounterUnitState.deserialize(reader),
    );
  }

  factory _version2(PayloadReader reader) {
    return NoiseChannelState(
      enabled: reader.get(boolean),
      constantVolume: reader.get(boolean),
      volume: reader.get(uint8),
      timerPeriod: reader.get(uint16),
      timer: reader.get(uint16),
      shiftRegister: reader.get(uint16),
      mode: reader.get(boolean),
      envelopeState: EnvelopeUnitState.deserialize(reader),
      lengthCounterState: LengthCounterUnitState.deserialize(reader),
    );
  }

  factory _version0(PayloadReader reader) {
    final enabled = reader.get(boolean);
    final constantVolume = reader.get(boolean);
    final volume = reader.get(uint8);

    reader.get(uint8); // period

    return NoiseChannelState(
      enabled: enabled,
      constantVolume: constantVolume,
      volume: volume,
      timerPeriod: reader.get(uint8),
      timer: reader.get(uint8),
      shiftRegister: reader.get(uint8),
      mode: reader.get(boolean),
      envelopeState: EnvelopeUnitState.deserialize(reader),
      lengthCounterState: LengthCounterUnitState.deserialize(reader),
    );
  }

  void serialize(PayloadWriter writer) {
    writer
      ..set(uint8, 2) // version
      ..set(boolean, enabled)
      ..set(boolean, constantVolume)
      ..set(uint8, volume)
      ..set(uint16, timerPeriod)
      ..set(uint16, timer)
      ..set(uint16, shiftRegister)
      ..set(boolean, mode);

    envelopeState.serialize(writer);
    lengthCounterState.serialize(writer);
  }
}
