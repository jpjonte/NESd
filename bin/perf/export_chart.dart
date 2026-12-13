// Usage:
//   dart bin/perf/export_chart.dart [--ref origin/main] [--data <file>] \
//     --out <path> [--require-data]

import 'dart:convert';
import 'dart:io';

import 'chart_source.dart';

void main(List<String> args) {
  final opts = parseArgs(args);
  final outPath = opts['out'];

  if (outPath == null) {
    stderr.writeln('Missing --out <path>');

    exit(2);
  }

  final root = repoRoot();

  if (root == null) {
    stderr.writeln('Not inside a git checkout');

    exit(2);
  }

  final Map<String, Object?> data;

  try {
    data = loadChartData(
      root: root,
      ref: opts['ref'] ?? 'origin/main',
      dataPath: opts['data'],
      requireData: opts.containsKey('require-data'),
    );
  } on ChartSourceException catch (e) {
    stderr.writeln(e.message);

    exit(1);
  }

  final json = jsonEncode(data);

  File(outPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(json);

  final kb = (utf8.encode(json).length / 1024).toStringAsFixed(1);

  stdout.writeln(
    'Wrote $outPath ($kb KB, ${(data['series']! as List).length} series, '
    '${(data['commits']! as List).length} commits)',
  );
}
