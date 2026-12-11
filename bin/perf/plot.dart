// Usage:
//   fvm dart run bin/perf/plot.dart [--ref origin/main] [--data <file>] \
//     [--out bin/perf/results/chart.html]
// --data defaults to results.jsonl on the perf-data branch.

import 'dart:convert';
import 'dart:io';

import 'chart_data.dart';

void main(List<String> args) {
  final opts = _args(args);
  final ref = opts['ref'] ?? 'origin/main';
  final outPath = opts['out'] ?? 'bin/perf/results/chart.html';
  final root = _git(['rev-parse', '--show-toplevel'])?.trim();

  if (root == null) {
    stderr.writeln('Not inside a git checkout');

    exit(2);
  }

  if (_git(['rev-parse', '--verify', '-q', '$ref^{commit}']) == null) {
    stderr.writeln(
      opts.containsKey('ref')
          ? 'Cannot resolve --ref $ref'
          : 'Cannot resolve $ref; run `git fetch origin` or pass --ref',
    );

    exit(1);
  }

  final axisLog = _git([
    'log',
    '--first-parent',
    '--reverse',
    '--format=%H%x09%cI%x09%s',
    ref,
  ]);

  final tags = _git([
    'for-each-ref',
    'refs/tags',
    '--format=%(refname:short) %(objectname) %(*objectname)',
  ]);

  final data = buildChartData(
    points: parsePoints(_readData(opts['data'])),
    axis: parseAxis(axisLog ?? ''),
    tagsBySha: parseTags(tags ?? ''),
  );

  data['ref'] = ref;
  data['commitUrl'] = switch (_git(['remote', 'get-url', 'origin'])) {
    final remote? => commitUrlBase(remote),
    null => null,
  };

  final offAxis = data['offAxis']! as int;

  if (offAxis > 0) {
    stderr.writeln(
      "$offAxis result rows are on commits not in $ref's first-parent "
      'history; they are not drawn',
    );
  }

  final template = File('$root/bin/perf/chart_template.html')
      .readAsStringSync();

  File(outPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(embedChartData(template, data));

  stdout.writeln('Wrote $outPath');
}

String _readData(String? path) {
  if (path != null) {
    return File(path).readAsStringSync();
  }

  final data = _git(['show', 'perf-data:results.jsonl']);

  if (data == null) {
    stderr.writeln('No perf-data:results.jsonl; rendering no results');
  }

  return data ?? '';
}

String? _git(List<String> args) {
  final result = Process.runSync('git', args, stdoutEncoding: utf8);

  if (result.exitCode != 0) {
    return null;
  }

  return result.stdout as String;
}

Map<String, String> _args(List<String> args) {
  final opts = <String, String>{};

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];

    if (!arg.startsWith('--')) {
      continue;
    }

    final next = i + 1 < args.length ? args[i + 1] : null;

    if (next == null || next.startsWith('--')) {
      opts[arg.substring(2)] = 'true';

      continue;
    }

    opts[arg.substring(2)] = next;
    i++;
  }

  return opts;
}
