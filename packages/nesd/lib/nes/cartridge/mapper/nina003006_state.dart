import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const NINA003006State({
  required final int prgBank,
  required final int chrBank,
  required super.id,
}) extends MapperState {
  factory deserialize(PayloadReader reader, int id) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => NINA003006State._version0(reader, id),
      _ => throw InvalidSerializationVersion('NINA-003-006', version),
    };
  }

  factory _version0(PayloadReader reader, int id) {
    return NINA003006State(
      id: id,
      prgBank: reader.get(uint8),
      chrBank: reader.get(uint8),
    );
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
