import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const MMC2State({
  required final int prgBank,
  required final List<int> chrBank0,
  required final List<int> chrBank1,
  required final int chrLatch0,
  required final int chrLatch1,
  required final int mirroring,
  super.id = 9,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => MMC2State._version0(reader),
      _ => throw InvalidSerializationVersion('MMC2', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return MMC2State(
      prgBank: reader.get(uint8),
      chrBank0: [reader.get(uint8), reader.get(uint8)],
      chrBank1: [reader.get(uint8), reader.get(uint8)],
      chrLatch0: reader.get(uint8),
      chrLatch1: reader.get(uint8),
      mirroring: reader.get(uint8),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, prgBank)
      ..set(uint8, chrBank0[0])
      ..set(uint8, chrBank0[1])
      ..set(uint8, chrBank1[0])
      ..set(uint8, chrBank1[1])
      ..set(uint8, chrLatch0)
      ..set(uint8, chrLatch1)
      ..set(uint8, mirroring);
  }
}
