// Usage:
//   fvm dart run bin/perf/plot.dart [--ref origin/main] [--data <file>] \
//     [--out bin/perf/results/chart.html]
// --data defaults to results.jsonl on the perf-data branch.

import 'dart:io';

import 'chart_data.dart';
import 'chart_source.dart';

void main(List<String> args) {
  final opts = parseArgs(args);
  final ref = opts['ref'] ?? 'origin/main';
  final outPath = opts['out'] ?? 'bin/perf/results/chart.html';
  final root = repoRoot();

  if (root == null) {
    stderr.writeln('Not inside a git checkout');

    exit(2);
  }

  final Map<String, Object?> data;

  try {
    data = loadChartData(root: root, ref: ref, dataPath: opts['data']);
  } on ChartSourceException catch (e) {
    stderr.writeln(e.message);

    exit(1);
  }

  final offAxis = data['offAxis']! as int;

  if (offAxis > 0) {
    stderr.writeln(
      "$offAxis result rows are on commits not in $ref's first-parent "
      'history; they are not drawn',
    );
  }

  final template = File('$root/bin/perf/chart_template.html')
      .readAsStringSync();
  final script = File('$root/website/web/js/perf-chart.js').readAsStringSync();
  final html = embedChartData(embedChartScript(template, script), data);

  File(outPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(html);

  stdout.writeln('Wrote $outPath');
}
