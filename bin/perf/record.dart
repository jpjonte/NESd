// Usage:
//   dart run bin/perf/record.dart --results <file> --commit <sha> \
//     --commit-time <iso> --expect <n> [--param key=value]... <log-file>...

import 'dart:io';

import 'benchmark_point.dart';

void main(List<String> args) {
  final opts = _args(args);
  final results = opts.options['results'];
  final commit = opts.options['commit'];
  final commitTimeText = opts.options['commit-time'];
  final expect = int.tryParse(opts.options['expect'] ?? '');

  if (results == null ||
      commit == null ||
      commitTimeText == null ||
      expect == null ||
      opts.logs.isEmpty) {
    _fail(
      'Usage: record.dart --results <file> --commit <sha> --commit-time <iso> '
      '--expect <n> [--param key=value]... <log-file>...',
    );
  }

  if (!RegExp(r'^[0-9a-f]{40}$').hasMatch(commit)) {
    _fail('--commit must be 40 hex characters: $commit');
  }

  final commitTime = DateTime.tryParse(commitTimeText);

  if (commitTime == null) {
    _fail('--commit-time is not ISO-8601: $commitTimeText');
  }

  final params = <String, String>{};

  for (final param in opts.params) {
    final eq = param.indexOf('=');

    if (eq <= 0) {
      _fail('--param must be key=value: $param');
    }

    params[param.substring(0, eq)] = param.substring(eq + 1);
  }

  final ts = DateTime.now().toUtc();
  final points = <BenchmarkPoint>[];
  var failed = false;

  for (final path in opts.logs) {
    final file = File(path);

    if (!file.existsSync()) {
      stderr.writeln('$path: log file not found');
      failed = true;

      continue;
    }

    final parsed = parseBenchmarkOutput(file.readAsLinesSync());

    if (!parsed.done) {
      stderr.writeln('$path: missing NESD_BENCH_DONE line');
      failed = true;

      continue;
    }

    if (parsed.lines.length != expect) {
      stderr.writeln(
        '$path: expected $expect bench lines, found ${parsed.lines.length}',
      );
      failed = true;

      continue;
    }

    for (final line in parsed.lines) {
      points.add(
        BenchmarkPoint.fromBenchmarkLine(
          line,
          commit: commit,
          commitTime: commitTime,
          ts: ts,
          params: params,
        ),
      );
    }
  }

  if (failed) {
    exit(1);
  }

  final buffer = StringBuffer();

  for (final point in points) {
    buffer.writeln(point.toJson());
  }

  final out = File(results);

  out.parent.createSync(recursive: true);
  out.writeAsStringSync(buffer.toString(), mode: FileMode.append);

  stdout.writeln(
    'Recorded ${points.length} points for ${commit.substring(0, 7)}',
  );
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(2);
}

({Map<String, String> options, List<String> params, List<String> logs}) _args(
  List<String> args,
) {
  final options = <String, String>{};
  final params = <String>[];
  final logs = <String>[];

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];

    if (!arg.startsWith('--')) {
      logs.add(arg);

      continue;
    }

    if (i + 1 >= args.length) {
      _fail('Missing value for $arg');
    }

    final value = args[++i];

    if (arg == '--param') {
      params.add(value);
    } else {
      options[arg.substring(2)] = value;
    }
  }

  return (options: options, params: params, logs: logs);
}
