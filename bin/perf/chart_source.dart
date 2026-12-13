import 'dart:convert';
import 'dart:io';

import 'chart_data.dart';

class ChartSourceException implements Exception {
  const ChartSourceException(this.message);

  final String message;

  @override
  String toString() => message;
}

Map<String, Object?> loadChartData({
  required String root,
  required String ref,
  String? dataPath,
  bool requireData = false,
}) {
  String? git(List<String> args) => _git(root, args);

  if (git(['rev-parse', '--verify', '-q', '$ref^{commit}']) == null) {
    throw ChartSourceException(
      'Cannot resolve $ref. Run `git fetch origin` or pass --ref',
    );
  }

  final axisLog = git([
    'log',
    '--first-parent',
    '--reverse',
    '--format=%H%x09%cI%x09%s',
    ref,
  ]);

  final tags = git([
    'for-each-ref',
    'refs/tags',
    '--format=%(refname:short) %(objectname) %(*objectname)',
  ]);

  final points = parsePoints(_readData(root, dataPath));

  if (requireData && points.isEmpty) {
    throw const ChartSourceException('No benchmark results found');
  }

  final data = buildChartData(
    points: points,
    axis: parseAxis(axisLog ?? ''),
    tagsBySha: parseTags(tags ?? ''),
  );

  if (requireData && (data['series']! as List).isEmpty) {
    throw ChartSourceException('No benchmark results on the axis of $ref');
  }

  data['ref'] = ref;
  data['commitUrl'] = switch (git(['remote', 'get-url', 'origin'])) {
    final remote? => commitUrlBase(remote),
    null => null,
  };

  return data;
}

String _readData(String root, String? path) {
  if (path != null) {
    try {
      return File(path).readAsStringSync();
    } on FileSystemException catch (e) {
      throw ChartSourceException('Cannot read --data $path: ${e.message}');
    }
  }

  for (final branch in ['perf-data', 'origin/perf-data']) {
    final data = _git(root, ['show', '$branch:results.jsonl']);

    if (data != null) {
      return data;
    }
  }

  stderr.writeln('No perf-data:results.jsonl');

  return '';
}

String? _git(String root, List<String> args) {
  final result = Process.runSync(
    'git',
    args,
    workingDirectory: root,
    stdoutEncoding: utf8,
  );

  if (result.exitCode != 0) {
    return null;
  }

  return result.stdout as String;
}

String? repoRoot() =>
    _git(Directory.current.path, ['rev-parse', '--show-toplevel'])?.trim();

Map<String, String> parseArgs(List<String> args) {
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
