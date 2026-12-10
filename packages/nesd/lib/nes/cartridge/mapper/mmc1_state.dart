import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';
import 'package:nesd/nes/serialization/nesd_uint64.dart';

class const MMC1State({
  required final int shift,
  required final int control,
  required final int chrBank0,
  required final int chrBank1,
  required final int prgBank,
  required final int lastWrite,
  super.id = 1,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => MMC1State._version0(reader),
      1 => MMC1State._version1(reader),
      _ => throw InvalidSerializationVersion('MMC1', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return MMC1State(
      shift: reader.get(uint8),
      control: reader.get(uint8),
      chrBank0: reader.get(uint8),
      chrBank1: reader.get(uint8),
      prgBank: reader.get(uint8),
      lastWrite: 0,
    );
  }

  factory _version1(PayloadReader reader) {
    return MMC1State(
      shift: reader.get(uint8),
      control: reader.get(uint8),
      chrBank0: reader.get(uint8),
      chrBank1: reader.get(uint8),
      prgBank: reader.get(uint8),
      lastWrite: reader.get(nesdUint64),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 1) // version
      ..set(uint8, shift)
      ..set(uint8, control)
      ..set(uint8, chrBank0)
      ..set(uint8, chrBank1)
      ..set(uint8, prgBank)
      ..set(nesdUint64, lastWrite);
  }
}
