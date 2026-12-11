import 'dart:math';
import 'dart:typed_data';

import 'package:nesd/nes/cartridge/cartridge_state.dart';
import 'package:nesd/nes/cartridge/mapper/mapper.dart';
import 'package:nesd/nes/database/database.dart';
import 'package:nesd/ui/emulator/rom_manager.dart';
import 'package:nesd/ui/file_picker/file_system/filesystem_file.dart';

// DO NOT REORDER: The order is part of the serialization format
enum NametableLayout { horizontal, vertical, four, singleUpper, singleLower }

enum RomFormat { iNes, nes20 }

enum ConsoleType { nes, vsSystem, playChoice10, extended }

enum TvSystem { ntsc, pal }

class Cartridge({
  required final FilesystemFile file,
  required final Uint8List rom,
  required final Uint8List prgRom,
  required final Uint8List chrRom,
  required final Uint8List chrRam,
  required final Uint8List prgRam,
  required final Uint8List prgSaveRam,
  required final NametableLayout nametableLayout,
  required final bool alternativeNametableLayout,
  required final bool hasBattery,
  required final bool hasTrainer,
  required final Mapper mapper,
  required final ConsoleType consoleType,
  required final RomFormat romFormat,
  required final TvSystem tvSystem,
  required final String fileHash,
  required final String romHash,
  required final String chrHash,
  required final String prgHash,
}) {
  this {
    mapper.cartridge = this;
  }

  late final NesDatabaseEntry? databaseEntry;

  CartridgeState get state => CartridgeState(
    prgRam: prgRam,
    prgSaveRam: prgSaveRam,
    chrRam: chrRam,
    mapperId: mapper.id,
    mapperState: mapper.state,
  );

  set state(CartridgeState state) {
    prgRam.setRange(0, min(prgRam.length, state.prgRam.length), state.prgRam);
    prgSaveRam.setRange(
      0,
      min(prgSaveRam.length, state.prgSaveRam.length),
      state.prgSaveRam,
    );
    chrRam.setRange(0, min(chrRam.length, state.chrRam.length), state.chrRam);

    mapper.state = state.mapperState;
  }

  RomInfo get romInfo => RomInfo(
    file: file,
    hash: fileHash,
    romHash: romHash,
    chrHash: chrHash,
    prgHash: prgHash,
  );

  void reset() {
    mapper.reset();
  }

  void softReset() {
    mapper.softReset();
  }

  void step() {
    mapper.step();
  }

  @pragma('vm:prefer-inline')
  int cpuRead(int address, {bool disableSideEffects = false}) {
    return mapper.cpuRead(address, disableSideEffects: disableSideEffects);
  }

  @pragma('vm:prefer-inline')
  int ppuRead(int address, {bool disableSideEffects = false}) {
    return mapper.ppuRead(address, disableSideEffects: disableSideEffects);
  }

  void cpuWrite(int address, int value) {
    mapper.cpuWrite(address, value);
  }

  void ppuWrite(int address, int value) {
    mapper.ppuWrite(address, value);
  }

  Uint8List? save() {
    if (!hasBattery) {
      return null;
    }

    final mapperSave = mapper.save();

    return mapperSave ?? prgSaveRam;
  }

  void load(Uint8List save) {
    if (!hasBattery) {
      return;
    }

    prgSaveRam.setRange(0, min(prgSaveRam.length, save.length), save);

    mapper.load(save);
  }
}
