import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'benchmark_point.dart';

const _bench =
    'I/flutter (123): NESD_BENCH label=mmc3_smb3_prg1 '
    'rom=mmc3_smb3_prg1.nes frames=1200 median_us=2310 p90_us=2475 '
    'flatout_fps=431.2\r';

BenchmarkPoint _point() => BenchmarkPoint.fromBenchmarkLine(
  parseBenchmarkOutput([_bench]).lines.single,
  commit: 'a' * 40,
  commitTime: DateTime.utc(2026, 11, 14, 18, 2, 11),
  ts: DateTime.utc(2026, 11, 15, 9),
  params: {'machine': 'mbp', 'bench': 'suite'},
);

void main() {
  test('parses bench lines with logcat prefixes and CRLF', () {
    final result = parseBenchmarkOutput([
      _bench,
      'noise',
      'NESD_BENCH_DONE count=1\r',
    ]);

    expect(result.lines, hasLength(1));
    expect(result.lines.single.label, 'mmc3_smb3_prg1');
    expect(result.lines.single.medianUs, 2310);
    expect(result.lines.single.p90Us, 2475);
    expect(result.lines.single.flatoutFps, 431.2);
    expect(result.done, isTrue);
  });

  test('missing done line is reported', () {
    expect(parseBenchmarkOutput([_bench, 'noise']).done, isFalse);
  });

  test('fromBenchLine maps label to rom param and metrics to values', () {
    final point = _point();

    expect(point.params, {
      'bench': 'suite',
      'machine': 'mbp',
      'rom': 'mmc3_smb3_prg1',
    });
    expect(point.values, {
      'fps_flatout': 431.2,
      'frame_us_median': 2310,
      'frame_us_p90': 2475,
    });
  });

  test('toJson is stable and round-trips', () {
    final point = _point();
    final json = jsonEncode(point.toMap());

    expect(json, startsWith('{"commit":"'));
    expect(
      json,
      contains(
        '"params":{"bench":"suite","machine":"mbp","rom":"mmc3_smb3_prg1"}',
      ),
    );

    final back = BenchmarkPoint.fromJson(
      jsonDecode(json) as Map<String, dynamic>,
    );

    expect(back.commit, point.commit);
    expect(back.commitTime, point.commitTime);
    expect(back.ts, point.ts);
    expect(back.params, point.params);
    expect(back.values, point.values);
  });

  group('record.dart', () {
    late Directory dir;
    late File log;
    late File results;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('record_test');
      log = File('${dir.path}/log.txt')
        ..writeAsStringSync('$_bench\nNESD_BENCH_DONE count=1\n');
      results = File('${dir.path}/results.jsonl');
    });

    tearDown(() => dir.deleteSync(recursive: true));

    Future<ProcessResult> run(String expected, [String? commit]) =>
        Process.run('fvm', [
          'dart',
          'run',
          'bin/perf/record.dart',
          '--results',
          results.path,
          '--commit',
          commit ?? 'a' * 40,
          '--commit-time',
          '2026-11-14T18:02:11Z',
          '--expect',
          expected,
          '--param',
          'machine=mbp',
          '--param',
          'bench=suite',
          log.path,
        ]);

    test('writes nothing when a log is short', () async {
      final short = await run('2');

      expect(short.exitCode, 1);
      expect(
        !results.existsSync() || results.readAsStringSync().isEmpty,
        isTrue,
      );

      final ok = await run('1');

      expect(ok.exitCode, 0, reason: '${ok.stderr}');
      expect(results.readAsLinesSync(), hasLength(1));
      expect(ok.stdout, contains('Recorded 1 points for aaaaaaa'));
    });

    test('rejects a malformed commit', () async {
      final bad = await run('1', 'xyz');

      expect(bad.exitCode, isNot(0));
      expect(results.existsSync(), isFalse);
    });
  });
}
