import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const Namco108State({
  required final int register,
  required final int r0,
  required final int r1,
  required final int r2,
  required final int r3,
  required final int r4,
  required final int r5,
  required final int r6,
  required final int r7,
  super.id = 206,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => Namco108State._version0(reader),
      _ => throw InvalidSerializationVersion('Namco108', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return Namco108State(
      register: reader.get(uint8),
      r0: reader.get(uint8),
      r1: reader.get(uint8),
      r2: reader.get(uint8),
      r3: reader.get(uint8),
      r4: reader.get(uint8),
      r5: reader.get(uint8),
      r6: reader.get(uint8),
      r7: reader.get(uint8),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, register)
      ..set(uint8, r0)
      ..set(uint8, r1)
      ..set(uint8, r2)
      ..set(uint8, r3)
      ..set(uint8, r4)
      ..set(uint8, r5)
      ..set(uint8, r6)
      ..set(uint8, r7);
  }
}
