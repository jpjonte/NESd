import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/apu/expansion/namco163_audio_state.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const Namco163State({
  required final int prgBank0,
  required final int prgBank1,
  required final int prgBank2,
  required final List<bool> prgRamWriteProtect,
  required final List<int> chrBanks,
  required final bool disableNametables0,
  required final bool disableNametables1,
  required final int irqCounter,
  required final bool irqEnabled,
  required final Namco163AudioState audioState,
  super.id = 19,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => Namco163State._version0(reader),
      1 => Namco163State._version1(reader),
      _ => throw InvalidSerializationVersion('Namco 163', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return Namco163State(
      prgBank0: reader.get(uint8),
      prgBank1: reader.get(uint8),
      prgBank2: reader.get(uint8),
      prgRamWriteProtect: reader.get(list(boolean)),
      chrBanks: reader.get(list(uint8)),
      disableNametables0: reader.get(boolean),
      disableNametables1: reader.get(boolean),
      irqCounter: reader.get(uint16),
      irqEnabled: reader.get(boolean),
      audioState: Namco163AudioState.initial(),
    );
  }

  factory _version1(PayloadReader reader) {
    return Namco163State(
      prgBank0: reader.get(uint8),
      prgBank1: reader.get(uint8),
      prgBank2: reader.get(uint8),
      prgRamWriteProtect: reader.get(list(boolean)),
      chrBanks: reader.get(list(uint8)),
      disableNametables0: reader.get(boolean),
      disableNametables1: reader.get(boolean),
      irqCounter: reader.get(uint16),
      irqEnabled: reader.get(boolean),
      audioState: Namco163AudioState.deserialize(reader),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 1) // version
      ..set(uint8, prgBank0)
      ..set(uint8, prgBank1)
      ..set(uint8, prgBank2)
      ..set(list(boolean), prgRamWriteProtect)
      ..set(list(uint8), chrBanks)
      ..set(boolean, disableNametables0)
      ..set(boolean, disableNametables1)
      ..set(uint16, irqCounter)
      ..set(boolean, irqEnabled);

    audioState.serialize(writer);
  }
}
