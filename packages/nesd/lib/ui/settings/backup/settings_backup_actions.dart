import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class const SettingsBackupActions() {
  Future<Uri?> exportBackup(String contents, {required String fileName}) =>
      FilePicker.saveFile(
        bytes: utf8.encode(contents),
        fileName: fileName,
        linuxOptions: const LinuxOptions(saveExtensions: ['json']),
        darwinOptions: const DarwinOptions(saveExtensions: ['json']),
        windowsOptions: const WindowsOptions(saveExtensions: ['json']),
      );

  Future<PlatformFile?> pickBackup() =>
      FilePicker.pickFile(type: .custom, allowedExtensions: ['json']);
}

final settingsBackupActionsProvider = Provider<SettingsBackupActions>(
  (ref) => const SettingsBackupActions(),
);
