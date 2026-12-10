import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';

class const SweepUnitState({
  required final bool enabled,
  required final bool muting,
  required final int value,
  required final int period,
  required final int shift,
  required final bool negate,
  required final bool reload,
}) {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => SweepUnitState._version0(reader),
      _ => throw InvalidSerializationVersion('SweepUnitState', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return SweepUnitState(
      enabled: reader.get(boolean),
      muting: reader.get(boolean),
      value: reader.get(uint8),
      period: reader.get(uint8),
      shift: reader.get(uint8),
      negate: reader.get(boolean),
      reload: reader.get(boolean),
    );
  }

  void serialize(PayloadWriter writer) {
    writer
      ..set(uint8, 0) // version
      ..set(boolean, enabled)
      ..set(boolean, muting)
      ..set(uint8, value)
      ..set(uint8, period)
      ..set(uint8, shift)
      ..set(boolean, negate)
      ..set(boolean, reload);
  }
}
