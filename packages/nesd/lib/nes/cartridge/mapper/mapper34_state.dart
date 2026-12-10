import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const Mapper34State({
  required final int prgBank,
  required final int chrBank0,
  required final int chrBank1,
  required super.id,
}) extends MapperState {
  factory deserialize(PayloadReader reader, int id) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => Mapper34State._version0(reader, id),
      _ => throw InvalidSerializationVersion('Mapper34', version),
    };
  }

  factory _version0(PayloadReader reader, int id) {
    return Mapper34State(
      id: id,
      prgBank: reader.get(uint8),
      chrBank0: reader.get(uint8),
      chrBank1: reader.get(uint8),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, prgBank)
      ..set(uint8, chrBank0)
      ..set(uint8, chrBank1);
  }
}
