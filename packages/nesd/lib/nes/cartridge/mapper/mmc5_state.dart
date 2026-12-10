import 'package:binarize/binarize.dart';
import 'package:nesd/exception/invalid_serialization_version.dart';
import 'package:nesd/nes/apu/expansion/mmc5_audio_state.dart';
import 'package:nesd/nes/cartridge/mapper/mapper_state.dart';
import 'package:nesd/nes/cartridge/mapper/mmc5.dart';

class const MMC5State({
  required final int prgBankMode,
  required final int prgRamProtect1,
  required final int prgRamProtect2,
  required final List<int> prgRegisters,
  required final int chrBankMode,
  required final List<int> chrRegisters,
  required final Uint8List exram,
  required final Uint8List filledNametable,
  required final int lastChrAddress,
  required final int chrPageHigh,
  required final int nametables,
  required final int fillModeTile,
  required final int fillModeColor,
  required final int lastPpuAddress,
  required final int ppuIdleCountdown,
  required final bool ppuInFrame,
  required final int ppuNtReadCount,
  required final int scanline,
  required final int irqTargetScanline,
  required final bool irqEnabled,
  required final bool irqPending,
  required final int multiplicand,
  required final int multiplier,
  required final int tileCounter,
  required final bool lastExtraChr,
  required final bool splitEnabled,
  required final bool splitActive,
  required final SplitSide splitSide,
  required final int splitTile,
  required final int splitTileAddress,
  required final int splitScroll,
  required final int splitBank,
  required final int extendedRamMode,
  required final int extendedAttributeOffset,
  required final int extendedAttributeFetchCountdown,
  required final int extendedAttributeChrBank,
  required final Mmc5AudioState audioState,
  super.id = 5,
}) extends MapperState {
  factory deserialize(PayloadReader reader) {
    final version = reader.get(uint8);

    return switch (version) {
      0 => MMC5State._version0(reader),
      1 => MMC5State._version1(reader),
      2 => MMC5State._version2(reader),
      _ => throw InvalidSerializationVersion('MMC5', version),
    };
  }

  factory _version0(PayloadReader reader) {
    return MMC5State(
      prgBankMode: reader.get(uint8),
      prgRamProtect1: reader.get(uint8),
      prgRamProtect2: reader.get(uint8),
      prgRegisters: reader.get(list(uint8)),
      chrBankMode: reader.get(uint8),
      chrRegisters: reader.get(list(uint8)),
      exram: Uint8List.fromList(reader.get(list(uint8))),
      filledNametable: Uint8List.fromList(reader.get(list(uint8))),
      lastChrAddress: reader.get(uint16),
      chrPageHigh: reader.get(uint8),
      nametables: reader.get(uint8),
      fillModeTile: reader.get(uint8),
      fillModeColor: reader.get(uint8),
      lastPpuAddress: reader.get(uint16),
      ppuIdleCountdown: reader.get(uint8),
      ppuInFrame: reader.get(boolean),
      ppuNtReadCount: reader.get(uint8),
      scanline: reader.get(uint8),
      irqTargetScanline: reader.get(uint8),
      irqEnabled: reader.get(boolean),
      irqPending: reader.get(boolean),
      multiplicand: reader.get(uint8),
      multiplier: reader.get(uint8),
      tileCounter: reader.get(uint8),
      lastExtraChr: reader.get(boolean),
      splitEnabled: reader.get(boolean),
      splitActive: reader.get(boolean),
      splitSide: reader.get(enumeration(SplitSide.values)),
      splitTile: reader.get(uint8),
      splitTileAddress: reader.get(uint16),
      splitScroll: reader.get(uint8),
      splitBank: reader.get(uint8),
      extendedRamMode: reader.get(uint8),
      extendedAttributeOffset: reader.get(uint8),
      extendedAttributeFetchCountdown: reader.get(uint8),
      extendedAttributeChrBank: reader.get(uint8),
      audioState: const Mmc5AudioState.initial(),
    );
  }

  factory _version1(PayloadReader reader) {
    return MMC5State(
      prgBankMode: reader.get(uint8),
      prgRamProtect1: reader.get(uint8),
      prgRamProtect2: reader.get(uint8),
      prgRegisters: reader.get(list(uint8)),
      chrBankMode: reader.get(uint8),
      chrRegisters: reader.get(list(uint16)),
      exram: Uint8List.fromList(reader.get(list(uint8))),
      filledNametable: Uint8List.fromList(reader.get(list(uint8))),
      lastChrAddress: reader.get(uint16),
      chrPageHigh: reader.get(uint8),
      nametables: reader.get(uint8),
      fillModeTile: reader.get(uint8),
      fillModeColor: reader.get(uint8),
      lastPpuAddress: reader.get(uint16),
      ppuIdleCountdown: reader.get(uint8),
      ppuInFrame: reader.get(boolean),
      ppuNtReadCount: reader.get(uint8),
      scanline: reader.get(uint8),
      irqTargetScanline: reader.get(uint8),
      irqEnabled: reader.get(boolean),
      irqPending: reader.get(boolean),
      multiplicand: reader.get(uint8),
      multiplier: reader.get(uint8),
      tileCounter: reader.get(uint8),
      lastExtraChr: reader.get(boolean),
      splitEnabled: reader.get(boolean),
      splitActive: reader.get(boolean),
      splitSide: reader.get(enumeration(SplitSide.values)),
      splitTile: reader.get(uint8),
      splitTileAddress: reader.get(uint16),
      splitScroll: reader.get(uint8),
      splitBank: reader.get(uint8),
      extendedRamMode: reader.get(uint8),
      extendedAttributeOffset: reader.get(uint16),
      extendedAttributeFetchCountdown: reader.get(uint8),
      extendedAttributeChrBank: reader.get(uint8),
      audioState: const Mmc5AudioState.initial(),
    );
  }

  factory _version2(PayloadReader reader) {
    return MMC5State(
      prgBankMode: reader.get(uint8),
      prgRamProtect1: reader.get(uint8),
      prgRamProtect2: reader.get(uint8),
      prgRegisters: reader.get(list(uint8)),
      chrBankMode: reader.get(uint8),
      chrRegisters: reader.get(list(uint16)),
      exram: Uint8List.fromList(reader.get(list(uint8))),
      filledNametable: Uint8List.fromList(reader.get(list(uint8))),
      lastChrAddress: reader.get(uint16),
      chrPageHigh: reader.get(uint8),
      nametables: reader.get(uint8),
      fillModeTile: reader.get(uint8),
      fillModeColor: reader.get(uint8),
      lastPpuAddress: reader.get(uint16),
      ppuIdleCountdown: reader.get(uint8),
      ppuInFrame: reader.get(boolean),
      ppuNtReadCount: reader.get(uint8),
      scanline: reader.get(uint8),
      irqTargetScanline: reader.get(uint8),
      irqEnabled: reader.get(boolean),
      irqPending: reader.get(boolean),
      multiplicand: reader.get(uint8),
      multiplier: reader.get(uint8),
      tileCounter: reader.get(uint8),
      lastExtraChr: reader.get(boolean),
      splitEnabled: reader.get(boolean),
      splitActive: reader.get(boolean),
      splitSide: reader.get(enumeration(SplitSide.values)),
      splitTile: reader.get(uint8),
      splitTileAddress: reader.get(uint16),
      splitScroll: reader.get(uint8),
      splitBank: reader.get(uint8),
      extendedRamMode: reader.get(uint8),
      extendedAttributeOffset: reader.get(uint16),
      extendedAttributeFetchCountdown: reader.get(uint8),
      extendedAttributeChrBank: reader.get(uint8),
      audioState: Mmc5AudioState.deserialize(reader),
    );
  }

  @override
  void serialize(PayloadWriter writer) {
    super.serialize(writer);

    writer
      ..set(uint8, 2) // version
      ..set(uint8, prgBankMode)
      ..set(uint8, prgRamProtect1)
      ..set(uint8, prgRamProtect2)
      ..set(list(uint8), prgRegisters)
      ..set(uint8, chrBankMode)
      ..set(list(uint16), chrRegisters)
      ..set(list(uint8), exram)
      ..set(list(uint8), filledNametable)
      ..set(uint16, lastChrAddress)
      ..set(uint8, chrPageHigh)
      ..set(uint8, nametables)
      ..set(uint8, fillModeTile)
      ..set(uint8, fillModeColor)
      ..set(uint16, lastPpuAddress)
      ..set(uint8, ppuIdleCountdown)
      ..set(boolean, ppuInFrame)
      ..set(uint8, ppuNtReadCount)
      ..set(uint8, scanline)
      ..set(uint8, irqTargetScanline)
      ..set(boolean, irqEnabled)
      ..set(boolean, irqPending)
      ..set(uint8, multiplicand)
      ..set(uint8, multiplier)
      ..set(uint8, tileCounter)
      ..set(boolean, lastExtraChr)
      ..set(boolean, splitEnabled)
      ..set(boolean, splitActive)
      ..set(enumeration(SplitSide.values), splitSide)
      ..set(uint8, splitTile)
      ..set(uint16, splitTileAddress)
      ..set(uint8, splitScroll)
      ..set(uint8, splitBank)
      ..set(uint8, extendedRamMode)
      ..set(uint16, extendedAttributeOffset)
      ..set(uint8, extendedAttributeFetchCountdown)
      ..set(uint8, extendedAttributeChrBank);

    audioState.serialize(writer);
  }
}
