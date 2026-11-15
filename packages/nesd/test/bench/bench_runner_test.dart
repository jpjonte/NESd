import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nesd/bench/bench_runner.dart';

void main() {
  test('runBench measures frames and produces a parseable log line', () {
    const romPath = '../../roms/test/scanline/scanline.nes';

    if (!File(romPath).existsSync()) {
      fail('golden ROM missing: $romPath (run from packages/nesd)');
    }

    final result = runBenchmark(
      label: 'scanline',
      romPath: romPath,
      frames: 30,
      warmupFrames: 5,
    );

    expect(result.frames, 30);
    expect(result.medianUs, greaterThan(0));
    expect(result.p90Us, greaterThanOrEqualTo(result.medianUs));
    expect(result.flatoutFps, greaterThan(0));
    expect(
      result.logLine,
      matches(
        r'^NESD_BENCH label=scanline rom=scanline\.nes frames=30 '
        r'median_us=\d+ '
        r'p90_us=\d+ flatout_fps=\d+(\.\d+)?$',
      ),
    );
  });

  test('suite marker lists entries in order with bench-dir paths', () {
    final marker = BenchmarkConfig.fromJson({
      'suite': [
        {'label': 'a', 'rom': 'a.nes'},
        {'label': "punch's!!", 'rom': 'b.nes'},
      ],
      'frames': 1200,
      'warmup': 60,
    }, benchDir: '/x/bench');

    expect(marker.entries.map((e) => e.label), ['a', "punch's!!"]);
    expect(marker.entries[1].romPath, '/x/bench/b.nes');
    expect(marker.frames, 1200);
    expect(marker.warmupFrames, 60);
  });

  test('single marker keeps working', () {
    final marker = BenchmarkConfig.fromJson({
      'rom': 'smb3.nes',
      'frames': 500,
    }, benchDir: '/x/bench');

    expect(marker.entries, hasLength(1));
    expect(marker.entries.single.label, 'smb3');
    expect(marker.frames, 500);
    expect(marker.warmupFrames, 60);
  });

  test(
    'readBenchmarkConfig deletes the marker and returns null without one',
    () async {
      final base = Directory.systemTemp.createTempSync('bench_marker');

      addTearDown(() => base.deleteSync(recursive: true));

      final file = File('${base.path}/bench/bench.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '{"suite": [{"label": "a", "rom": "a.nes"}], "frames": 10}',
        );

      final marker = await readBenchmarkConfig(baseDirectory: base);

      expect(marker, isNotNull);
      expect(file.existsSync(), isFalse);
      expect(await readBenchmarkConfig(baseDirectory: base), isNull);
    },
  );

  test('runBenchmarks benches every entry', () {
    final base = Directory.systemTemp.createTempSync('bench_suite');

    addTearDown(() => base.deleteSync(recursive: true));

    final benchDir = Directory('${base.path}/bench')..createSync();

    for (final name in ['s1.nes', 's2.nes']) {
      File(
        '../../roms/test/scanline/scanline.nes',
      ).copySync('${benchDir.path}/$name');
    }

    final marker = BenchmarkConfig.fromJson({
      'suite': [
        {'label': 's1', 'rom': 's1.nes'},
        {'label': 's2', 'rom': 's2.nes'},
      ],
      'frames': 10,
      'warmup': 2,
    }, benchDir: benchDir.path);

    final results = runBenchmarks(marker);

    expect(results.map((r) => r.label), ['s1', 's2']);
  });
}
