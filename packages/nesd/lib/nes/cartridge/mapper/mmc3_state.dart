import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';
import 'package:nesd/nes/serialization/nesd_uint64.dart';

class const MMC3State({
  required final int register,
  required final int r0,
  required final int r1,
  required final int r2,
  required final int r3,
  required final int r4,
  required final int r5,
  required final int r6,
  required final int r7,
  required final int prgBankMode,
  required final int chrBankMode,
  required final int mirroring,
  required final int irqCounter,
  required final int irqLatch,
  required final bool irqReload,
  required final bool irqEnabled,
  required final int a12LowStart,
  super.id = 4,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => MMC3State._version0(reader),
      _ => throw InvalidSerializationVersion('MMC3', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return MMC3State(
      register: reader.get(uint8),
      r0: reader.get(uint8),
      r1: reader.get(uint8),
      r2: reader.get(uint8),
      r3: reader.get(uint8),
      r4: reader.get(uint8),
      r5: reader.get(uint8),
      r6: reader.get(uint8),
      r7: reader.get(uint8),
      prgBankMode: reader.get(uint8),
      chrBankMode: reader.get(uint8),
      mirroring: reader.get(uint8),
      irqCounter: reader.get(uint8),
      irqLatch: reader.get(uint8),
      irqReload: reader.get(boolean),
      irqEnabled: reader.get(boolean),
      a12LowStart: reader.get(nesdUint64),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 0) // version
      ..set(uint8, register)
      ..set(uint8, r0)
      ..set(uint8, r1)
      ..set(uint8, r2)
      ..set(uint8, r3)
      ..set(uint8, r4)
      ..set(uint8, r5)
      ..set(uint8, r6)
      ..set(uint8, r7)
      ..set(uint8, prgBankMode)
      ..set(uint8, chrBankMode)
      ..set(uint8, mirroring)
      ..set(uint8, irqCounter)
      ..set(uint8, irqLatch)
      ..set(boolean, irqReload)
      ..set(boolean, irqEnabled)
      ..set(nesdUint64, a12LowStart);
  }
}
