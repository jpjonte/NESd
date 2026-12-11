import 'dart:isolate';

import 'package:nesd/log/log_level.dart';

class const NesIsolateConfig({
  required final SendPort hostPort,
  final String? lz4LibraryPath,
  final String? audioLibraryPath,
  final bool disableAudio = false,
  final LogLevel logLevel = LogLevel.info,
});
