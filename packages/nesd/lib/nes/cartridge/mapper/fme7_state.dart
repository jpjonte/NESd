import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/apu/expansion/sunsoft5b_audio_state.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const FME7State({
  required final int command,
  required final List<int> prgBanks,
  required final List<int> chrBanks,
  required final int workRamBank,
  required final bool workRamSelected,
  required final bool workRamEnabled,
  required final int arrangement,
  required final int irqCounter,
  required final bool irqCounterEnabled,
  required final bool irqEnabled,
  required final Sunsoft5BAudioState audioState,
  super.id = 69,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => FME7State._version0(reader),
      _ => throw InvalidSerializationVersion('FME7', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return FME7State(
      command: reader.get(uint8),
      prgBanks: [for (var i = 0; i < 3; i++) reader.get(uint8)],
      chrBanks: [for (var i = 0; i < 8; i++) reader.get(uint8)],
      workRamBank: reader.get(uint8),
      workRamSelected: reader.get(boolean),
      workRamEnabled: reader.get(boolean),
      arrangement: reader.get(uint8),
      irqCounter: reader.get(uint16),
      irqCounterEnabled: reader.get(boolean),
      irqEnabled: reader.get(boolean),
      audioState: Sunsoft5BAudioState.deserialize(reader),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, command);

    for (final bank in prgBanks) {
      writer.set(uint8, bank);
    }

    for (final bank in chrBanks) {
      writer.set(uint8, bank);
    }

    writer
      ..set(uint8, workRamBank)
      ..set(boolean, workRamSelected)
      ..set(boolean, workRamEnabled)
      ..set(uint8, arrangement)
      ..set(uint16, irqCounter)
      ..set(boolean, irqCounterEnabled)
      ..set(boolean, irqEnabled);

    audioState.serialize(writer);
  }
}
