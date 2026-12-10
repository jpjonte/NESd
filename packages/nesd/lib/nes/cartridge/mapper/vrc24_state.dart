import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';

class const VRC24State({
  required super.id,
  required final List<int> prgBanks,
  required final List<int> chrBanks,
  required final int mirroring,
  required final bool swapMode,
  required final bool workRamEnabled,
  required final int latch,
  required final int irqLatch,
  required final int irqCounter,
  required final int irqPrescaler,
  required final bool irqEnabled,
  required final bool irqEnableAfterAck,
  required final bool irqCycleMode,
}) extends MapperState {
  factory deserialize(PayloadReader reader, int id) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => VRC24State._version0(reader, id),
      _ => throw InvalidSerializationVersion('VRC24', version),
    };
  }

  factory _version0(PayloadReader reader, int id) {
    return VRC24State(
      id: id,
      prgBanks: [for (var i = 0; i < 2; i++) reader.get(uint8)],
      chrBanks: [for (var i = 0; i < 8; i++) reader.get(uint16)],
      mirroring: reader.get(uint8),
      swapMode: reader.get(boolean),
      workRamEnabled: reader.get(boolean),
      latch: reader.get(uint8),
      irqLatch: reader.get(uint8),
      irqCounter: reader.get(uint8),
      irqPrescaler: reader.get(uint16),
      irqEnabled: reader.get(boolean),
      irqEnableAfterAck: reader.get(boolean),
      irqCycleMode: reader.get(boolean),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer.set(uint8, 0); // version

    for (final bank in prgBanks) {
      writer.set(uint8, bank);
    }

    for (final bank in chrBanks) {
      writer.set(uint16, bank);
    }

    writer
      ..set(uint8, mirroring)
      ..set(boolean, swapMode)
      ..set(boolean, workRamEnabled)
      ..set(uint8, latch)
      ..set(uint8, irqLatch)
      ..set(uint8, irqCounter)
      ..set(uint16, irqPrescaler)
      ..set(boolean, irqEnabled)
      ..set(boolean, irqEnableAfterAck)
      ..set(boolean, irqCycleMode);
  }
}
