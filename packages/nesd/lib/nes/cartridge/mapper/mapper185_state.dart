import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const Mapper185State({
  required final int latch,
  required final int disabledReads,
  super.id = 185,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => Mapper185State._version0(reader),
      _ => throw InvalidSerializationVersion('Mapper185', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return Mapper185State(
      latch: reader.get(uint8),
      disabledReads: reader.get(uint8),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, latch)
      ..set(uint8, disabledReads);
  }
}
