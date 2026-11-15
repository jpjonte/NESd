import 'dart:convert';
import 'dart:io';

import 'package:nesd/nes/cartridge/cartridge_factory.dart';
import 'package:nesd/nes/database/database.dart';
import 'package:nesd/nes/event/event_bus.dart';
import 'package:nesd/nes/nes.dart';
import 'package:nesd/ui/emulator/rom_manager.dart';
import 'package:nesd/ui/file_picker/file_system/filesystem_file.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class const _BenchDatabase() implements NesDatabase {
  @override
  NesDatabaseEntry? find(RomInfo info) => null;

  @override
  Future<void> get ready => .value();
}

const benchDoneLine = 'NESD_BENCH_DONE';

class const BenchmarkConfig({
  required final List<({String label, String romPath})> entries,
  required final int frames,
  required final int warmupFrames,
}) {
  factory fromJson(
    Map<String, dynamic> json, {
    required String benchDir,
  }) {
    final entries = switch (json['suite']) {
      final List<dynamic> suite => [
        for (final entry in suite.cast<Map<String, dynamic>>())
          (
            label: entry['label'] as String,
            romPath: p.join(benchDir, entry['rom'] as String),
          ),
      ],
      _ => [
        (
          label: p.basenameWithoutExtension(json['rom'] as String),
          romPath: p.join(benchDir, json['rom'] as String),
        ),
      ],
    };

    return BenchmarkConfig(
      entries: entries,
      frames: (json['frames'] as num?)?.toInt() ?? 3000,
      warmupFrames: (json['warmup'] as num?)?.toInt() ?? 60,
    );
  }
}

class const BenchResult({
  required final String label,
  required final String rom,
  required final int frames,
  required final int medianUs,
  required final int p90Us,
  required final double flatoutFps,
}) {
  String get logLine =>
      'NESD_BENCH label=$label rom=$rom frames=$frames '
      'median_us=$medianUs p90_us=$p90Us '
      'flatout_fps=${flatoutFps.toStringAsFixed(1)}';
}

Future<BenchmarkConfig?> readBenchmarkConfig({Directory? baseDirectory}) async {
  final Directory base;

  if (baseDirectory case final directory?) {
    base = directory;
  } else {
    try {
      base = Platform.isAndroid
          ? (await getExternalStorageDirectory())!
          : await getApplicationSupportDirectory();
    } on Object {
      return null;
    }
  }

  final benchDir = p.join(base.path, 'bench');
  final marker = File(p.join(benchDir, 'bench.json'));

  if (!marker.existsSync()) {
    return null;
  }

  final content = marker.readAsStringSync();

  marker.deleteSync();

  try {
    return BenchmarkConfig.fromJson(
      jsonDecode(content) as Map<String, dynamic>,
      benchDir: benchDir,
    );
  } on Object {
    return null;
  }
}

List<BenchResult> runBenchmarks(BenchmarkConfig marker) => [
  for (final entry in marker.entries)
    runBenchmark(
      label: entry.label,
      romPath: entry.romPath,
      frames: marker.frames,
      warmupFrames: marker.warmupFrames,
    ),
];

BenchResult runBenchmark({
  required String label,
  required String romPath,
  required int frames,
  required int warmupFrames,
}) {
  final bytes = File(romPath).readAsBytesSync();
  const factory = CartridgeFactory(database: _BenchDatabase());

  final cartridge = factory.fromFile(
    FilesystemFile(path: romPath, name: p.basename(romPath), type: .file),
    bytes,
  )..databaseEntry = null;

  final nes = NES(cartridge: cartridge, eventBus: EventBus())..reset();

  void runFrame() {
    final target = nes.ppu.frames + 1;

    while (nes.ppu.frames < target) {
      nes.step();

      nes.apu.sampleIndex = 0;
    }
  }

  for (var i = 0; i < warmupFrames; i++) {
    runFrame();
  }

  final frameTimesUs = List<int>.filled(frames, 0);
  final stopwatch = Stopwatch()..start();

  for (var i = 0; i < frames; i++) {
    final before = stopwatch.elapsedMicroseconds;

    runFrame();

    frameTimesUs[i] = stopwatch.elapsedMicroseconds - before;
  }

  final totalUs = stopwatch.elapsedMicroseconds;

  frameTimesUs.sort();

  return BenchResult(
    label: label,
    rom: p.basename(romPath),
    frames: frames,
    medianUs: frameTimesUs[frames ~/ 2],
    p90Us: frameTimesUs[(frames * 9) ~/ 10],
    flatoutFps: frames * 1e6 / totalUs,
  );
}
