import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _script = '${Directory.current.path}/../../bin/perf/export_chart.dart';

String _git(Directory dir, List<String> args) {
  final result = Process.runSync('git', [
    '-c',
    'user.name=t',
    '-c',
    'user.email=t@t',
    ...args,
  ], workingDirectory: dir.path);

  expect(result.exitCode, 0, reason: '${result.stderr}');

  return (result.stdout as String).trim();
}

String _point(String sha) => jsonEncode({
  'commit': sha,
  'commit_time': '2026-11-01T00:00:00.000Z',
  'ts': '2026-11-02T00:00:00.000Z',
  'params': {'bench': 'suite', 'machine': 'mbp', 'rom': 'smb3'},
  'values': {'frame_us_median': 10, 'frame_us_p90': 11, 'fps_flatout': 1000},
});

Directory _repo({required bool withResults}) {
  final dir = Directory.systemTemp.createTempSync('export_chart_test');

  _git(dir, ['init', '-q', '-b', 'main']);
  _git(dir, ['commit', '-q', '--allow-empty', '-m', 'First']);

  final first = _git(dir, ['rev-parse', 'HEAD']);

  _git(dir, ['commit', '-q', '--allow-empty', '-m', 'Second']);

  final second = _git(dir, ['rev-parse', 'HEAD']);

  _git(dir, ['tag', '1.0.0']);
  _git(dir, ['checkout', '-q', '--orphan', 'perf-data']);
  _git(dir, ['rm', '-rfq', '--ignore-unmatch', '.']);

  File('${dir.path}/results.jsonl').writeAsStringSync(
    withResults ? '${_point(first)}\n${_point(second)}\n' : '',
  );

  _git(dir, ['add', 'results.jsonl']);
  _git(dir, ['commit', '-q', '-m', 'Results']);
  _git(dir, ['checkout', '-q', 'main']);

  return dir;
}

final _dart = () {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];

  return flutterRoot == null
      ? 'dart'
      : '$flutterRoot/bin/cache/dart-sdk/bin/dart';
}();

ProcessResult _run(Directory repo, List<String> args) =>
    Process.runSync(_dart, [_script, ...args], workingDirectory: repo.path);

void main() {
  late Directory repo;
  late String out;

  tearDown(() => repo.deleteSync(recursive: true));

  group('with results', () {
    setUp(() {
      repo = _repo(withResults: true);
      out = '${repo.path}/perf.json';
    });

    test('exports series, commits and releases', () {
      final result = _run(repo, ['--ref', 'main', '--out', out]);

      expect(result.exitCode, 0, reason: '${result.stderr}');

      final json =
          jsonDecode(File(out).readAsStringSync()) as Map<String, dynamic>;

      expect(json['commits'], hasLength(2));
      expect(json['series'], hasLength(1));
      expect(json['releases'], [
        {'i': 1, 'tag': '1.0.0'},
      ]);
    });

    test('fails when the ref is missing', () {
      final result = _run(repo, ['--ref', 'origin/main', '--out', out]);

      expect(result.exitCode, 1);
      expect(result.stderr, contains('Cannot resolve origin/main'));
    });
  });

  test('reads results from origin/perf-data when there is no local branch', () {
    repo = _repo(withResults: true);

    final sha = _git(repo, ['rev-parse', 'perf-data']);

    _git(repo, ['update-ref', 'refs/remotes/origin/perf-data', sha]);
    _git(repo, ['branch', '-D', 'perf-data']);

    final out = '${repo.path}/perf.json';
    final result = _run(repo, ['--ref', 'main', '--out', out]);

    expect(result.exitCode, 0, reason: '${result.stderr}');

    final json =
        jsonDecode(File(out).readAsStringSync()) as Map<String, dynamic>;

    expect(json['series'], hasLength(1));
  });

  test('fails when the --data file is missing', () {
    repo = _repo(withResults: false);

    final result = _run(repo, [
      '--ref',
      'main',
      '--data',
      '${repo.path}/nope.jsonl',
      '--out',
      '${repo.path}/perf.json',
    ]);

    expect(result.exitCode, 1);
    expect(result.stderr, contains('Cannot read --data'));
    expect(result.stderr, isNot(contains('#0')));
  });

  group('without results', () {
    setUp(() {
      repo = _repo(withResults: false);
      out = '${repo.path}/perf.json';
    });

    test('--require-data fails on empty results', () {
      final result = _run(repo, [
        '--ref',
        'main',
        '--out',
        out,
        '--require-data',
      ]);

      expect(result.exitCode, 1);
      expect(result.stderr, contains('No benchmark results'));
    });

    test('without --require-data writes an empty chart', () {
      final result = _run(repo, ['--ref', 'main', '--out', out]);

      expect(result.exitCode, 0, reason: '${result.stderr}');

      final json =
          jsonDecode(File(out).readAsStringSync()) as Map<String, dynamic>;

      expect(json['series'], isEmpty);
    });
  });
}
