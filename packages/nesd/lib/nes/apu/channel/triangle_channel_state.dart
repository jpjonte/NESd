import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/apu/unit/length_counter_unit_state.dart';

class const TriangleChannelState({
  required final bool enabled,
  required final bool control,
  required final int dutyIndex,
  required final int linearCounterPeriod,
  required final int linearCounter,
  required final int timer,
  required final int timerPeriod,
  required final bool reload,
  required final LengthCounterUnitState lengthCounterState,
}) {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => TriangleChannelState._version0(reader),
      1 => TriangleChannelState._version1(reader),
      _ => throw InvalidSerializationVersion('TriangleChannelState', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return TriangleChannelState(
      enabled: reader.get(boolean),
      control: reader.get(boolean),
      dutyIndex: reader.get(uint8),
      linearCounterPeriod: reader.get(uint8),
      linearCounter: reader.get(uint8),
      timer: reader.get(uint8),
      timerPeriod: reader.get(uint8),
      reload: reader.get(boolean),
      lengthCounterState: LengthCounterUnitState.deserialize(reader),
    );
  }

  factory _version1(PayloadReader reader) {
    return TriangleChannelState(
      enabled: reader.get(boolean),
      control: reader.get(boolean),
      dutyIndex: reader.get(uint8),
      linearCounterPeriod: reader.get(uint8),
      linearCounter: reader.get(uint8),
      timer: reader.get(uint16),
      timerPeriod: reader.get(uint16),
      reload: reader.get(boolean),
      lengthCounterState: LengthCounterUnitState.deserialize(reader),
    );
  }

  void serialize(PayloadWriter writer) {
    writer
      ..set(uint8, 1) // version
      ..set(boolean, enabled)
      ..set(boolean, control)
      ..set(uint8, dutyIndex)
      ..set(uint8, linearCounterPeriod)
      ..set(uint8, linearCounter)
      ..set(uint16, timer)
      ..set(uint16, timerPeriod)
      ..set(boolean, reload);

    lengthCounterState.serialize(writer);
  }
}
