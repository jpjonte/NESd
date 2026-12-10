import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const AXROMState({
  required final int prgBank,
  required final int vramBank,
  super.id = 7,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => AXROMState.version0(reader),
      _ => throw InvalidSerializationVersion('AXROM', version),
    };
  }

  factory version0(PayloadReader reader) {
    return AXROMState(prgBank: reader.get(uint8), vramBank: reader.get(uint8));
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, prgBank)
      ..set(uint8, vramBank);
  }
}
