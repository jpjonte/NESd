import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nesd/nes/ppu/palette/pal_file.dart';

class const PaletteActions() {
  Future<Uri?> exportPalette(String name, List<int> rgb) => FilePicker.saveFile(
    bytes: writePalFile(rgb),
    fileName: '$name.pal',
    linuxOptions: const LinuxOptions(saveExtensions: ['pal']),
    darwinOptions: const DarwinOptions(saveExtensions: ['pal']),
    windowsOptions: const WindowsOptions(saveExtensions: ['pal']),
  );
}

final paletteActionsProvider = Provider<PaletteActions>(
  (ref) => const PaletteActions(),
);
