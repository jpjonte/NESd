import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:nesd/nes/cartridge/cartridge.dart';
import 'package:nesd/ui/common/key_value.dart';

/// Cartridge metadata for the debug info panel.
///
/// The full [Cartridge] lives in the emulator isolate and isn't reachable
/// from the UI, so this carries only the fields the panel displays.
@immutable
class const CartridgeInfo({
  required final String filename,
  required final RomFormat romFormat,
  required final int prgRomSize,
  required final int chrRomSize,
  required final NametableLayout nametableLayout,
  required final bool alternativeNametableLayout,
  required final bool hasBattery,
  required final bool hasTrainer,
  required final ConsoleType consoleType,
  required final String mapperName,
  required final int mapperId,
  required final int subMapperId,
  required final int prgRamSize,
  required final int prgSaveRamSize,
  required final TvSystem tvSystem,
}) {
  factory fromCartridge(Cartridge cartridge) => CartridgeInfo(
    filename: File(cartridge.file.name).uri.pathSegments.last,
    romFormat: cartridge.romFormat,
    prgRomSize: cartridge.prgRom.length,
    chrRomSize: cartridge.chrRom.length,
    nametableLayout: cartridge.nametableLayout,
    alternativeNametableLayout: cartridge.alternativeNametableLayout,
    hasBattery: cartridge.hasBattery,
    hasTrainer: cartridge.hasTrainer,
    consoleType: cartridge.consoleType,
    mapperName: cartridge.mapper.name,
    mapperId: cartridge.mapper.id,
    subMapperId: cartridge.mapper.subMapperId,
    prgRamSize: cartridge.prgRam.length,
    prgSaveRamSize: cartridge.prgSaveRam.length,
    tvSystem: cartridge.tvSystem,
  );
}

class const CartridgeInfoWidget({required final CartridgeInfo info, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KeyValue('Filename', info.filename),
          KeyValue('ROM format', info.romFormat.toString()),
          KeyValue('PRG ROM size', '${info.prgRomSize} bytes'),
          KeyValue('CHR ROM size', '${info.chrRomSize} bytes'),
          KeyValue('Nametable layout', '${info.nametableLayout}'),
          KeyValue(
            'Alternative nametable layout',
            '${info.alternativeNametableLayout}',
          ),
          KeyValue('Has battery', '${info.hasBattery}'),
          KeyValue('Has trainer', '${info.hasTrainer}'),
          KeyValue('Console type', '${info.consoleType}'),
          KeyValue(
            'Mapper',
            '${info.mapperName} (${info.mapperId}'
                ', submapper ${info.subMapperId})',
          ),
          KeyValue('PRG Work RAM size', '${info.prgRamSize} bytes'),
          KeyValue('PRG Save RAM size', '${info.prgSaveRamSize} bytes'),
          KeyValue('TV system', '${info.tvSystem}'),
        ],
      ),
    );
  }
}
