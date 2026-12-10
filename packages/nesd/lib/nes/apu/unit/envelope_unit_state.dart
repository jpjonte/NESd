import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';

class const EnvelopeUnitState({
  required final int volume,
  required final int period,
  required final int timer,
  required final bool start,
  required final bool loop,
}) {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => EnvelopeUnitState._version0(reader),
      _ => throw InvalidSerializationVersion('EnvelopeUnitState', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return EnvelopeUnitState(
      volume: reader.get(uint8),
      period: reader.get(uint8),
      timer: reader.get(uint8),
      start: reader.get(boolean),
      loop: reader.get(boolean),
    );
  }

  void serialize(PayloadWriter writer) {
    writer
      ..set(uint8, 0) // version
      ..set(uint8, volume)
      ..set(uint8, period)
      ..set(uint8, timer)
      ..set(boolean, start)
      ..set(boolean, loop);
  }
}
