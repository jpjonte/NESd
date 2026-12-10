import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const BandaiDiscreteState({
  required final int prgBank,
  required final int chrBank,
  required final int nametable,
  required super.id,
}) extends MapperState {
  factory deserialize(PayloadReader reader, int id) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => BandaiDiscreteState._version0(reader, id),
      _ => throw InvalidSerializationVersion('BandaiDiscrete', version),
    };
  }

  factory _version0(PayloadReader reader, int id) {
    return BandaiDiscreteState(
      id: id,
      prgBank: reader.get(uint8),
      chrBank: reader.get(uint8),
      nametable: reader.get(uint8),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, prgBank)
      ..set(uint8, chrBank)
      ..set(uint8, nametable);
  }
}
