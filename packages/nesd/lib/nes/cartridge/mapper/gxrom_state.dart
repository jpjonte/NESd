import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const GxROMState({
  required final int prgBank,
  required final int chrBank,
  super.id = 66,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => GxROMState._version0(reader),
      _ => throw InvalidSerializationVersion('GxROM', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return GxROMState(prgBank: reader.get(uint8), chrBank: reader.get(uint8));
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, prgBank)
      ..set(uint8, chrBank);
  }
}
