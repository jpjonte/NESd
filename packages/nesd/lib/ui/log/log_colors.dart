import 'package:material_ui/material_ui.dart';
import 'package:nesd/log/log.dart';
import 'package:nesd/ui/theme/base.dart';

const logTimestampColor = Colors.white38;

Color logLevelColor(LogLevel level) => switch (level) {
  .debug => Colors.white54,
  .info => Colors.white,
  .warning => Colors.orange,
  .error => nesdRed.shade300,
};

Color logChannelColor(LogChannel channel) => switch (channel) {
  LogChannel.app => Colors.blue.shade300,
  .rom => Colors.deepPurple.shade200,
  .emulator => Colors.cyan.shade300,
  .audio => Colors.green.shade300,
  .video => Colors.pink.shade200,
  .input => Colors.lime.shade300,
  .settings => Colors.teal.shade200,
  .storage => Colors.indigo.shade200,
  .telemetry => Colors.blueGrey.shade300,
};
